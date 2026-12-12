import 'dart:async';

/// Coalesces bursts of change signals into a couple of refreshes.
///
/// Plugging a controller raises several device notifications at once, hence
/// the settle delay. The confirmation refresh exists because
/// Windows.Gaming.Input updates its own controller list asynchronously and
/// may lag behind the device notification. Both are one-shot timers started
/// by a signal: nothing runs periodically.
class RefreshScheduler {
  RefreshScheduler(
    this._refresh, {
    this.settleDelay = const Duration(milliseconds: 300),
    this.confirmationDelay = const Duration(seconds: 2),
  });

  final void Function() _refresh;
  final Duration settleDelay;
  final Duration confirmationDelay;

  Timer? _settleTimer;
  Timer? _confirmationTimer;

  void request() {
    cancel();
    _settleTimer = Timer(settleDelay, () {
      _refresh();
      _confirmationTimer = Timer(confirmationDelay, _refresh);
    });
  }

  void cancel() {
    _settleTimer?.cancel();
    _confirmationTimer?.cancel();
  }
}
