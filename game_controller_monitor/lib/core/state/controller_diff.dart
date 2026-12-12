import '../models/game_controller.dart';
import '../observer/controller_change.dart';

/// Computes the changes between two snapshots keyed by controller id. An
/// unchanged controller yields nothing, which keeps observers quiet.
abstract final class ControllerDiff {
  static List<ControllerChange> between(
    Map<String, GameController> previous,
    Map<String, GameController> current,
  ) {
    final changes = <ControllerChange>[
      for (final controller in previous.values)
        if (!current.containsKey(controller.id))
          ControllerDisconnected(controller),
    ];

    for (final controller in current.values) {
      final before = previous[controller.id];
      if (before == null) {
        changes.add(ControllerConnected(controller));
      } else if (before != controller) {
        changes.add(ControllerUpdated(controller));
      }
    }
    return changes;
  }
}
