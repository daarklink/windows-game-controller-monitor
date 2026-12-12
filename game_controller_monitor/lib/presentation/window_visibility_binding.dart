import 'package:flutter/widgets.dart';

import '../core/monitoring/monitoring_demand.dart';

/// Stops monitoring while the window is minimised: Flutter reports the
/// window as hidden then, and as shown again once restored.
///
/// The state itself is followed rather than `onShow`/`onHide`, because a
/// window started minimised may jump from detached to resumed without any
/// "show".
class WindowVisibilityBinding {
  /// [initiallyVisible] is false for a background start. Monitoring then
  /// waits for the user to open the window (resumed): for a window started
  /// minimised, the Windows embedder reports "inactive", as if it were shown.
  WindowVisibilityBinding(this._demand, {bool initiallyVisible = true})
    : _awaitingFirstOpen = !initiallyVisible {
    _listener = AppLifecycleListener(onStateChange: _onStateChange);
    if (initiallyVisible) _setVisible(true);
  }

  final MonitoringDemand _demand;
  late final AppLifecycleListener _listener;
  bool _awaitingFirstOpen;

  void _onStateChange(AppLifecycleState state) {
    if (_awaitingFirstOpen && state != AppLifecycleState.resumed) return;
    _awaitingFirstOpen = false;
    _setVisible(
      state == AppLifecycleState.resumed || state == AppLifecycleState.inactive,
    );
  }

  void _setVisible(bool visible) => visible
      ? _demand.require(MonitoringReason.visibleWindow)
      : _demand.release(MonitoringReason.visibleWindow);

  void dispose() {
    _listener.dispose();
    _setVisible(false);
  }
}
