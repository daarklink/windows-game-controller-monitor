import 'package:game_controller_monitor/core/models/connection_type.dart';
import 'package:game_controller_monitor/core/models/controller_connection.dart';
import 'package:game_controller_monitor/core/platform/controller_platform.dart';

class FakeSignal implements ChangeSignal {
  void Function()? listener;

  bool get isStarted => listener != null;

  void fire() => listener?.call();

  @override
  void start(void Function() onChanged) => listener = onChanged;

  @override
  void stop() => listener = null;
}

class FakePlatform implements ControllerPlatform, ControllerConnectionSource {
  final signal = FakeSignal();
  List<ControllerConnection> current = [];
  int reads = 0;

  @override
  List<ControllerConnection> readConnections() {
    reads++;
    return current;
  }

  @override
  ControllerConnectionSource get connections => this;

  @override
  List<ChangeSignal> get changeSignals => [signal];

  @override
  bool signalsBatteryChangesOver(ConnectionType type) =>
      type == ConnectionType.bluetooth;

  @override
  void dispose() {}
}
