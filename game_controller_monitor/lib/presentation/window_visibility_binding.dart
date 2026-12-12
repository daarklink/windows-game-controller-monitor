import 'package:flutter/widgets.dart';

import '../core/monitoring/monitoring_demand.dart';

/// Stops monitoring while the window is minimised: Flutter reports the
/// window as hidden then, and as shown again once restored.
class WindowVisibilityBinding {
  WindowVisibilityBinding(this._demand) {
    _listener = AppLifecycleListener(onShow: _onShow, onHide: _onHide);
    _onShow();
  }

  final MonitoringDemand _demand;
  late final AppLifecycleListener _listener;

  void _onShow() => _demand.require(MonitoringReason.visibleWindow);

  void _onHide() => _demand.release(MonitoringReason.visibleWindow);

  void dispose() {
    _listener.dispose();
    _onHide();
  }
}
