import '../models/game_controller.dart';
import 'controller_observer.dart';

sealed class ControllerChange {
  const ControllerChange(this.controller);

  final GameController controller;

  void dispatchTo(ControllerObserver observer);
}

final class ControllerConnected extends ControllerChange {
  const ControllerConnected(super.controller);

  @override
  void dispatchTo(ControllerObserver observer) =>
      observer.onControllerConnected(controller);
}

final class ControllerUpdated extends ControllerChange {
  const ControllerUpdated(super.controller);

  @override
  void dispatchTo(ControllerObserver observer) =>
      observer.onControllerUpdated(controller);
}

final class ControllerDisconnected extends ControllerChange {
  const ControllerDisconnected(super.controller);

  @override
  void dispatchTo(ControllerObserver observer) =>
      observer.onControllerDisconnected(controller);
}
