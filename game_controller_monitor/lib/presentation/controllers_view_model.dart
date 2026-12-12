import 'package:flutter/foundation.dart';

import '../core/models/game_controller.dart';
import '../core/observer/controller_observer.dart';

/// Exposes the connected controllers to the widgets, in connection order.
class ControllersViewModel extends ChangeNotifier
    implements ControllerObserver {
  final _controllers = <String, GameController>{};

  List<GameController> get controllers =>
      List.unmodifiable(_controllers.values);

  @override
  void onControllerConnected(GameController controller) => _put(controller);

  @override
  void onControllerUpdated(GameController controller) => _put(controller);

  @override
  void onControllerDisconnected(GameController controller) {
    _controllers.remove(controller.id);
    notifyListeners();
  }

  void _put(GameController controller) {
    _controllers[controller.id] = controller;
    notifyListeners();
  }
}
