import 'package:flutter_test/flutter_test.dart';
import 'package:game_controller_monitor/core/models/battery_info.dart';
import 'package:game_controller_monitor/core/models/connection_type.dart';
import 'package:game_controller_monitor/core/models/game_controller.dart';
import 'package:game_controller_monitor/presentation/tray/tray_entries.dart';

import '../core/test_fixtures.dart';

GameController xbox(String id, BatteryInfo battery) => GameController(
  id: id,
  model: xboxSeries,
  connectionType: ConnectionType.bluetooth,
  battery: battery,
);

void main() {
  test('shows the app icon when no controller is connected', () {
    expect(TrayEntries.of(const []).single, isA<AppTrayEntry>());
  });

  test('shows one battery icon per controller, described in its tooltip', () {
    final entries = TrayEntries.of([
      xbox(
        'a',
        const BatteryLevel(percent: 88, chargeState: ChargeState.discharging),
      ),
      xbox('b', const BatteryUnknown()),
    ]);

    expect(entries, everyElement(isA<ControllerTrayEntry>()));
    expect(
      entries.first.tooltip,
      '${xboxSeries.name}\n88 % · sur batterie · Bluetooth',
    );
    expect(entries.last.tooltip, endsWith('niveau non communiqué · Bluetooth'));
  });

  test('marks approximate levels and last Bluetooth measurements', () {
    final entries = TrayEntries.of([
      xbox(
        'a',
        const BatteryLevel(
          percent: 100,
          chargeState: ChargeState.idle,
          accuracy: BatteryAccuracy.approximate,
        ),
      ),
      xbox(
        'b',
        const BatteryLevel(
          percent: 88,
          chargeState: ChargeState.idle,
          accuracy: BatteryAccuracy.lastMeasured,
        ),
      ),
    ]);

    expect(entries.first.tooltip, contains('≈ 100 % · branchée'));
    expect(
      entries.last.tooltip,
      contains('88 % · branchée · dernière mesure Bluetooth'),
    );
  });
}
