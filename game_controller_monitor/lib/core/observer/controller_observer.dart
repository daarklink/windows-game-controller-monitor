import '../models/game_controller.dart';

/// Receives the changes of the connected controllers. Implemented by the UI
/// today, and meant for the future tray icon as well.
abstract interface class ControllerObserver {
  void onControllerConnected(GameController controller);

  /// Battery level, charge state or connection type changed.
  void onControllerUpdated(GameController controller);

  void onControllerDisconnected(GameController controller);
}
