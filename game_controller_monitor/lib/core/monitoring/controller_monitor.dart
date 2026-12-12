import 'dart:developer' as developer;

import '../platform/controller_platform.dart';
import '../state/controller_registry.dart';
import 'controller_snapshot_builder.dart';
import 'fallback_refresh.dart';
import 'refresh_scheduler.dart';

/// Keeps [registry] in sync with the connected controllers while running.
///
/// Snapshots are read in response to platform signals only. Once stopped,
/// signals are unsubscribed and timers cancelled: nothing consumes CPU.
class ControllerMonitor {
  ControllerMonitor(
    this._platform, {
    ControllerSnapshotBuilder? snapshots,
    ControllerRegistry? registry,
  }) : _snapshots = snapshots ?? ControllerSnapshotBuilder(),
       registry = registry ?? ControllerRegistry() {
    _scheduler = RefreshScheduler(_refresh);
    _fallback = FallbackRefresh(_refresh);
  }

  final ControllerPlatform _platform;
  final ControllerSnapshotBuilder _snapshots;
  final ControllerRegistry registry;
  late final RefreshScheduler _scheduler;
  late final FallbackRefresh _fallback;

  bool _running = false;

  bool get isRunning => _running;

  void start() {
    if (_running) return;
    _running = true;
    for (final signal in _platform.changeSignals) {
      signal.start(_scheduler.request);
    }
    _refresh();
  }

  void stop() {
    if (!_running) return;
    _running = false;
    for (final signal in _platform.changeSignals) {
      signal.stop();
    }
    _scheduler.cancel();
    _fallback.stop();
  }

  /// For changes the platform cannot signal, such as a new preference.
  void refresh() => _refresh();

  void dispose() {
    stop();
    _platform.dispose();
  }

  void _refresh() {
    if (!_running) return;
    try {
      final connections = _platform.connections.readConnections();
      final controllers = _snapshots.build(connections);
      registry.apply(controllers);
      _fallback.update(
        needed: controllers.any(
          (c) => !_platform.signalsBatteryChangesOver(c.connectionType),
        ),
      );
    } on Exception catch (error, stackTrace) {
      developer.log(
        'Controller snapshot failed',
        name: 'ControllerMonitor',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
