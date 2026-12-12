import '../identity/controller_identity_resolver.dart';
import '../models/battery_info.dart';
import '../models/controller_connection.dart';
import '../models/game_controller.dart';

/// Turns the connections reported by the platform into physical controllers.
class ControllerSnapshotBuilder {
  ControllerSnapshotBuilder({ControllerIdentityResolver? identities})
    : _identities = identities ?? ControllerIdentityResolver();

  final ControllerIdentityResolver _identities;

  List<GameController> build(List<ControllerConnection> connections) {
    final physicalIds = _identities.resolve(connections);
    final controllers = <String, GameController>{};

    for (final connection in connections) {
      final candidate = GameController.fromConnection(
        physicalIds[connection.id]!,
        connection,
      );
      controllers.update(
        candidate.id,
        (existing) => _mostInformative(existing, candidate),
        ifAbsent: () => candidate,
      );
    }
    return controllers.values.toList();
  }

  /// Two connections of one controller only coexist during a handover.
  GameController _mostInformative(GameController a, GameController b) =>
      a.battery is! BatteryLevel && b.battery is BatteryLevel ? b : a;
}
