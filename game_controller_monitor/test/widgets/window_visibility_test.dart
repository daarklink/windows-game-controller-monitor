import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_controller_monitor/core/monitoring/controller_monitor.dart';
import 'package:game_controller_monitor/core/monitoring/monitoring_demand.dart';
import 'package:game_controller_monitor/presentation/window_visibility_binding.dart';

import '../fakes/fake_controller_platform.dart';

void main() {
  late ControllerMonitor monitor;
  late WindowVisibilityBinding binding;

  setUp(() => monitor = ControllerMonitor(FakePlatform()));

  tearDown(() {
    binding.dispose();
    monitor.dispose();
  });

  void enter(WidgetTester tester, AppLifecycleState state) =>
      tester.binding.handleAppLifecycleStateChanged(state);

  testWidgets('monitors while the window is shown, not while minimised', (
    tester,
  ) async {
    binding = WindowVisibilityBinding(MonitoringDemand(monitor));
    expect(monitor.isRunning, isTrue);

    enter(tester, AppLifecycleState.inactive);
    enter(tester, AppLifecycleState.hidden);
    expect(monitor.isRunning, isFalse);

    enter(tester, AppLifecycleState.inactive);
    expect(monitor.isRunning, isTrue);
  });

  testWidgets('a background start waits for the user to open the window', (
    tester,
  ) async {
    enter(tester, AppLifecycleState.hidden);
    binding = WindowVisibilityBinding(
      MonitoringDemand(monitor),
      initiallyVisible: false,
    );

    // What the Windows embedder reports for a window started minimised.
    enter(tester, AppLifecycleState.inactive);
    expect(monitor.isRunning, isFalse);

    enter(tester, AppLifecycleState.resumed);
    expect(monitor.isRunning, isTrue);
  });
}
