import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_controller_monitor/core/models/battery_info.dart';
import 'package:game_controller_monitor/core/models/connection_type.dart';
import 'package:game_controller_monitor/core/models/controller_model.dart';
import 'package:game_controller_monitor/core/models/game_controller.dart';
import 'package:game_controller_monitor/core/preferences/preferences.dart';
import 'package:game_controller_monitor/presentation/controllers_view_model.dart';
import 'package:game_controller_monitor/presentation/settings_view_model.dart';
import 'package:game_controller_monitor/widgets/dashboard_page.dart';

import '../fakes/in_memory_preferences_store.dart';
import '../fakes/recording_file_revealer.dart';

const dualSenseOverUsb = GameController(
  id: 'ds',
  model: ControllerModel(
    family: ControllerFamily.playstation,
    name: 'DualSense',
  ),
  connectionType: ConnectionType.usb,
  battery: BatteryLevel(percent: 42, chargeState: ChargeState.charging),
);

const xboxOverBluetooth = GameController(
  id: 'xbox',
  model: ControllerModel(
    family: ControllerFamily.xbox,
    name: 'Xbox Series X|S',
  ),
  connectionType: ConnectionType.bluetooth,
  battery: BatteryUnknown(),
);

const xboxChargingOverUsb = GameController(
  id: 'xbox-usb',
  model: ControllerModel(
    family: ControllerFamily.xbox,
    name: 'Xbox Series X|S',
  ),
  connectionType: ConnectionType.usb,
  battery: BatteryLevel(
    percent: 100,
    chargeState: ChargeState.charging,
    accuracy: BatteryAccuracy.approximate,
  ),
);

void main() {
  late ControllersViewModel viewModel;
  late SettingsViewModel settings;

  setUp(() async {
    viewModel = ControllersViewModel();
    settings = SettingsViewModel(
      await Preferences.load(InMemoryPreferencesStore()),
      preferencesFilePath:
          r'C:\Users\me\AppData\Roaming\GameControllerMonitor\preferences.json',
      fileRevealer: RecordingFileRevealer(),
    );
  });

  Future<void> pumpDashboard(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      home: DashboardPage(viewModel: viewModel, settings: settings),
    ),
  );

  testWidgets('invites to connect a controller when none is present', (
    tester,
  ) async {
    await pumpDashboard(tester);

    expect(find.text('Aucune manette détectée'), findsOneWidget);
  });

  testWidgets('shows one card per controller with brand and battery', (
    tester,
  ) async {
    await pumpDashboard(tester);

    viewModel
      ..onControllerConnected(dualSenseOverUsb)
      ..onControllerConnected(xboxOverBluetooth);
    await tester.pumpAndSettle();

    expect(find.text('PLAYSTATION'), findsOneWidget);
    expect(find.text('DualSense'), findsOneWidget);
    expect(find.text('42 %'), findsOneWidget);
    expect(find.text('En charge'), findsOneWidget);
    expect(find.text('XBOX'), findsOneWidget);
    expect(find.text('Niveau de batterie non communiqué'), findsOneWidget);
  });

  testWidgets('explains the connection in a tooltip', (tester) async {
    await pumpDashboard(tester);
    viewModel.onControllerConnected(xboxOverBluetooth);
    await tester.pumpAndSettle();

    expect(find.byTooltip('Connectée en Bluetooth (sans fil)'), findsOneWidget);
  });

  testWidgets('removes the card when the controller disconnects', (
    tester,
  ) async {
    await pumpDashboard(tester);
    viewModel.onControllerConnected(xboxOverBluetooth);
    await tester.pumpAndSettle();

    viewModel.onControllerDisconnected(xboxOverBluetooth);
    await tester.pumpAndSettle();

    expect(find.text('Aucune manette détectée'), findsOneWidget);
  });

  testWidgets('flags an approximate level', (tester) async {
    await pumpDashboard(tester);
    viewModel.onControllerConnected(xboxChargingOverUsb);
    await tester.pumpAndSettle();

    expect(find.text('≈ 100 %'), findsOneWidget);
    expect(find.text('Niveau approximatif'), findsOneWidget);
  });
}
