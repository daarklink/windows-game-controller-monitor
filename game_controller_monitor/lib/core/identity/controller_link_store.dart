/// Remembers which connections belong to the same physical controller.
abstract interface class ControllerLinkStore {
  String? physicalIdOf(String connectionId);

  void link(String connectionId, String physicalId);
}

/// Links last for the session; a file-backed store would keep them across
/// restarts (see docs/evolutions.md).
class InMemoryControllerLinkStore implements ControllerLinkStore {
  final _physicalIds = <String, String>{};

  @override
  String? physicalIdOf(String connectionId) => _physicalIds[connectionId];

  @override
  void link(String connectionId, String physicalId) =>
      _physicalIds[connectionId] = physicalId;
}
