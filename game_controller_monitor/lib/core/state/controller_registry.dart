import '../models/game_controller.dart';
import '../observer/controller_change.dart';
import '../observer/controller_observer.dart';
import '../observer/controller_subject.dart';
import 'controller_diff.dart';

/// Holds the controllers connected right now and publishes what changes
/// from one snapshot to the next.
class ControllerRegistry with ControllerSubject {
  Map<String, GameController> _controllers = const {};

  List<GameController> get controllers =>
      List.unmodifiable(_controllers.values);

  void apply(List<GameController> snapshot) {
    final next = {for (final controller in snapshot) controller.id: controller};
    final changes = ControllerDiff.between(_controllers, next);
    _controllers = next;
    changes.forEach(publish);
  }

  /// A late observer, such as a tray icon created afterwards, first receives
  /// the controllers already connected.
  @override
  void addObserver(ControllerObserver observer) {
    super.addObserver(observer);
    for (final controller in _controllers.values) {
      ControllerConnected(controller).dispatchTo(observer);
    }
  }
}
