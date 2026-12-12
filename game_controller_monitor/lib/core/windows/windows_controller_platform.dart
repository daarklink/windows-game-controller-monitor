import '../models/connection_type.dart';
import '../platform/controller_platform.dart';
import 'signals/windows_change_signals.dart';
import 'wgi_controller_source.dart';

class WindowsControllerPlatform implements ControllerPlatform {
  WindowsControllerPlatform()
    : _source = WgiControllerSource(),
      changeSignals = [
        WindowsChangeSignals.controllerArrivals(),
        WindowsChangeSignals.bluetoothBatteryLevels(),
      ];

  final WgiControllerSource _source;

  @override
  final List<ChangeSignal> changeSignals;

  @override
  ControllerConnectionSource get connections => _source;

  @override
  bool signalsBatteryChangesOver(ConnectionType type) =>
      type == ConnectionType.bluetooth;

  /// The monitor stops the signals; only the WinRT objects remain to free.
  @override
  void dispose() => _source.dispose();
}
