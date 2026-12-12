import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_controller_monitor/core/models/connection_type.dart';
import 'package:game_controller_monitor/core/monitoring/controller_monitor.dart';
import 'package:game_controller_monitor/core/monitoring/monitoring_demand.dart';

import '../fakes/fake_controller_platform.dart';
import 'test_fixtures.dart';

void main() {
  late FakePlatform platform;
  late ControllerMonitor monitor;
  late MonitoringDemand demand;

  setUp(() {
    platform = FakePlatform();
    monitor = ControllerMonitor(platform);
    demand = MonitoringDemand(monitor);
  });

  test('reads controllers when a signal fires, not periodically', () {
    fakeAsync((async) {
      demand.require(MonitoringReason.visibleWindow);
      platform.current = [xboxConnection('bt', ConnectionType.bluetooth)];
      async.elapse(const Duration(minutes: 10));
      expect(monitor.registry.controllers, isEmpty);

      platform.signal.fire();
      async.elapse(const Duration(seconds: 3));

      expect(monitor.registry.controllers.single.id, 'bt');
    });
  });

  test('stops listening when the window is hidden', () {
    demand.require(MonitoringReason.visibleWindow);
    expect(platform.signal.isStarted, isTrue);

    demand.release(MonitoringReason.visibleWindow);

    expect(platform.signal.isStarted, isFalse);
  });

  test('keeps running while the tray still needs data', () {
    demand.require(MonitoringReason.visibleWindow);
    demand.require(MonitoringReason.trayIcon);

    demand.release(MonitoringReason.visibleWindow);

    expect(monitor.isRunning, isTrue);
  });

  test('refreshes USB batteries with the fallback timer only', () {
    fakeAsync((async) {
      platform.current = [xboxConnection('usb', ConnectionType.usb)];
      demand.require(MonitoringReason.visibleWindow);
      final readsAfterStart = platform.reads;

      async.elapse(const Duration(minutes: 3));
      expect(platform.reads, readsAfterStart + 3);

      demand.release(MonitoringReason.visibleWindow);
      async.elapse(const Duration(minutes: 3));
      expect(platform.reads, readsAfterStart + 3);
    });
  });
}
