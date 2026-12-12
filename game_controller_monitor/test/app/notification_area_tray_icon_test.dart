import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:game_controller_monitor/app/tray/notification_area_tray_icon.dart';
import 'package:game_controller_monitor/app/tray/notify_icon_host.dart';
import 'package:game_controller_monitor/core/models/battery_info.dart';
import 'package:game_controller_monitor/core/models/connection_type.dart';
import 'package:game_controller_monitor/core/models/game_controller.dart';
import 'package:game_controller_monitor/core/monitoring/controller_monitor.dart';
import 'package:game_controller_monitor/core/monitoring/monitoring_demand.dart';
import 'package:game_controller_monitor/presentation/controllers_view_model.dart';

import '../core/test_fixtures.dart';
import '../fakes/fake_controller_platform.dart';
import '../fakes/fake_notify_icon_host.dart';

const xbox = GameController(
  id: 'xbox',
  model: xboxSeries,
  connectionType: ConnectionType.bluetooth,
  battery: BatteryLevel(percent: 88, chargeState: ChargeState.discharging),
);

void main() {
  late ControllerMonitor monitor;
  late ControllersViewModel controllers;
  late FakeNotifyIconHost host;
  late NotificationAreaTrayIcon tray;
  final rendered = <(BatteryInfo, TrayIconStyle)>[];

  setUp(() {
    monitor = ControllerMonitor(FakePlatform());
    controllers = ControllersViewModel();
    host = FakeNotifyIconHost();
    rendered.clear();
    tray = NotificationAreaTrayIcon(
      controllers: controllers,
      demand: MonitoringDemand(monitor),
      host: host,
      appIconPath: ({required lightTaskbar}) =>
          lightTaskbar ? 'clair.ico' : 'sombre.ico',
      renderBattery: (battery, style) async {
        rendered.add((battery, style));
        return RgbaBitmap(size: style.size, rgba: Uint8List(0));
      },
    );
  });

  tearDown(() {
    tray.hide();
    monitor.dispose();
  });

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test(
    'shows the app icon matching the taskbar when no controller is connected',
    () async {
      host.currentStyle = const TrayIconStyle(size: 16, lightTaskbar: true);

      tray.show();
      await settle();

      expect((host.icons.single.image as IcoFileImage).path, 'clair.ico');
    },
  );

  test('shows one battery icon per connected controller', () async {
    tray.show();
    controllers.onControllerConnected(xbox);
    await settle();

    expect(host.icons.single.image, isA<RgbaBitmap>());
    expect(host.icons.single.tooltip, startsWith(xboxSeries.name));
    expect(rendered.last.$1, xbox.battery);
  });

  test('redraws when the taskbar style changes', () async {
    tray.show();
    controllers.onControllerConnected(xbox);
    await settle();

    host.currentStyle = const TrayIconStyle(size: 24, lightTaskbar: false);
    host.styleListener!();
    await settle();

    expect(rendered.last.$2.size, 24);
  });

  test('keeps monitoring and hides on close only while shown', () async {
    tray.show();
    await settle();
    expect(monitor.isRunning, isTrue);
    expect(host.hideOnClose, isTrue);

    tray.hide();
    await settle();
    expect(monitor.isRunning, isFalse);
    expect(host.hideOnClose, isFalse);
    expect(host.icons, isEmpty);
  });
}
