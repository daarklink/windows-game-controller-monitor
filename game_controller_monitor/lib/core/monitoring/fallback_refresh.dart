import 'dart:async';

/// Last-resort periodic refresh, only for batteries no signal reports.
///
/// Windows.Gaming.Input has no battery-changed event, and Windows publishes
/// battery notifications for Bluetooth devices only. Without this, a pad
/// charging over USB would show a frozen percentage. The timer runs only
/// while such a controller is connected and monitoring is active.
class FallbackRefresh {
  FallbackRefresh(this._refresh, {this.interval = const Duration(minutes: 1)});

  final void Function() _refresh;
  final Duration interval;

  Timer? _timer;

  void update({required bool needed}) {
    if (!needed) return stop();
    _timer ??= Timer.periodic(interval, (_) => _refresh());
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }
}
