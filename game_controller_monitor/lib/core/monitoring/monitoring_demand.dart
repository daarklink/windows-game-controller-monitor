import 'controller_monitor.dart';

enum MonitoringReason {
  visibleWindow,

  /// Reserved for the future tray icon, which needs live levels while the
  /// window is hidden.
  trayIcon,
}

/// Runs the monitor while at least one consumer needs fresh data.
///
/// The window releases its demand when minimised, so monitoring stops; a
/// tray icon will simply hold its own demand to keep it alive.
class MonitoringDemand {
  MonitoringDemand(this._monitor);

  final ControllerMonitor _monitor;
  final _reasons = <MonitoringReason>{};

  void require(MonitoringReason reason) {
    _reasons.add(reason);
    _monitor.start();
  }

  void release(MonitoringReason reason) {
    _reasons.remove(reason);
    if (_reasons.isEmpty) _monitor.stop();
  }
}
