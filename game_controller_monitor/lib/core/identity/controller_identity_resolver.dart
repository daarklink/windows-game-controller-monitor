import '../models/controller_connection.dart';
import 'controller_link_store.dart';

/// Gives each connection the id of the physical controller behind it.
///
/// Windows exposes no identifier shared by the USB and Bluetooth connections
/// of a controller. A link is therefore inferred from a handover: plugging a
/// cable into a Bluetooth pad drops the Bluetooth connection and opens a USB
/// one within seconds, and the reverse happens on unplug. Learned links are
/// kept in the [ControllerLinkStore] so later switches are recognised at once.
class ControllerIdentityResolver {
  ControllerIdentityResolver({
    ControllerLinkStore? links,
    this.handoverWindow = const Duration(seconds: 15),
    DateTime Function()? clock,
  }) : _links = links ?? InMemoryControllerLinkStore(),
       _clock = clock ?? DateTime.now;

  final ControllerLinkStore _links;
  final DateTime Function() _clock;
  final Duration handoverWindow;

  Map<String, _Presence> _present = {};
  final _departures = <_Departure>[];

  /// Returns the physical id of every connection, keyed by connection id.
  Map<String, String> resolve(List<ControllerConnection> connections) {
    final now = _clock();
    _recordDepartures(connections, now);
    _departures.removeWhere((d) => now.difference(d.at) > handoverWindow);

    final physicalIds = <String, String>{
      for (final connection in connections)
        if (_present[connection.id] case final presence?)
          connection.id: presence.physicalId,
    };
    for (final connection in connections) {
      physicalIds[connection.id] ??= _identify(
        connection,
        taken: physicalIds.values.toSet(),
      );
    }
    _departures.removeWhere(
      (d) => physicalIds.containsValue(d.presence.physicalId),
    );

    _present = {
      for (final connection in connections)
        connection.id: _Presence(physicalIds[connection.id]!, connection),
    };
    return physicalIds;
  }

  void _recordDepartures(List<ControllerConnection> connections, DateTime now) {
    final currentIds = connections.map((c) => c.id).toSet();
    for (final MapEntry(key: id, value: presence) in _present.entries) {
      if (!currentIds.contains(id)) _departures.add(_Departure(presence, now));
    }
  }

  String _identify(
    ControllerConnection connection, {
    required Set<String> taken,
  }) {
    final linked = _links.physicalIdOf(connection.id);
    if (linked != null) return linked;

    final handover = _departures
        .where((d) => d.couldReappearAs(connection))
        .where((d) => !taken.contains(d.presence.physicalId))
        .firstOrNull;
    if (handover == null) return connection.id;

    _departures.remove(handover);
    _links.link(connection.id, handover.presence.physicalId);
    return handover.presence.physicalId;
  }
}

class _Presence {
  const _Presence(this.physicalId, this.connection);

  final String physicalId;
  final ControllerConnection connection;
}

class _Departure {
  const _Departure(this.presence, this.at);

  final _Presence presence;
  final DateTime at;

  bool couldReappearAs(ControllerConnection candidate) {
    final departed = presence.connection;
    return departed.vendorId == candidate.vendorId &&
        departed.model.family == candidate.model.family &&
        departed.type != candidate.type;
  }
}
