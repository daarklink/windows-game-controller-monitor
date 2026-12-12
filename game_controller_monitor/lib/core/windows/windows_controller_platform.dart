import '../models/connection_type.dart';
import '../platform/controller_platform.dart';
import 'battery/corrected_battery_source.dart';
import 'signals/windows_change_signals.dart';
import 'wgi_controller_source.dart';

class WindowsControllerPlatform implements ControllerPlatform {
  WindowsControllerPlatform() : this._(WgiControllerSource());

  WindowsControllerPlatform._(this._wgi)
    : connections = CorrectedBatterySource(_wgi),
      changeSignals = [
        WindowsChangeSignals.controllerArrivals(),
        WindowsChangeSignals.bluetoothBatteryLevels(),
      ];

  final WgiControllerSource _wgi;

  @override
  final ControllerConnectionSource connections;

  @override
  final List<ChangeSignal> changeSignals;

  @override
  bool signalsBatteryChangesOver(ConnectionType type) =>
      type == ConnectionType.bluetooth;

  /// The monitor stops the signals; only the WinRT objects remain to free.
  @override
  void dispose() => _wgi.dispose();
}
