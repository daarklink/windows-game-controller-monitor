import 'package:flutter_test/flutter_test.dart';
import 'package:game_controller_monitor/core/models/battery_info.dart';
import 'package:game_controller_monitor/core/models/connection_type.dart';
import 'package:game_controller_monitor/core/models/controller_connection.dart';
import 'package:game_controller_monitor/core/windows/battery/battery_corrector.dart';
import 'package:game_controller_monitor/core/windows/battery/bluetooth_battery.dart';
import 'package:game_controller_monitor/core/windows/battery/hardware_ids.dart';

import 'test_fixtures.dart';

const bluetoothProductId = 0x0B13;
const usbProductId = 0x0B12;

BluetoothBattery gatt(int percent, {bool isConnected = true}) =>
    BluetoothBattery(
      hardwareIds: (vendorId: 0x045E, productId: bluetoothProductId),
      percent: percent,
      isConnected: isConnected,
    );

ControllerConnection usbXbox(ChargeState chargeState) => ControllerConnection(
  id: 'usb',
  vendorId: 0x045E,
  productId: usbProductId,
  model: xboxSeries,
  type: ConnectionType.usb,
  battery: BatteryLevel(percent: 100, chargeState: chargeState),
);

void main() {
  const corrector = BatteryCorrector();

  group('Bluetooth', () {
    final placeholder = xboxConnection(
      'bt',
      ConnectionType.bluetooth,
      battery: const BatteryLevel(
        percent: 10,
        chargeState: ChargeState.discharging,
      ),
    );

    test('replaces the WGI placeholder with the GATT measurement', () {
      final corrected = corrector.correct(placeholder, [gatt(88)]);

      expect(
        corrected.battery,
        const BatteryLevel(percent: 88, chargeState: ChargeState.discharging),
      );
    });

    test('prefers the connected twin over a switched-off one', () {
      final corrected = corrector.correct(placeholder, [
        gatt(40, isConnected: false),
        gatt(88),
      ]);

      expect((corrected.battery as BatteryLevel).percent, 88);
    });

    test('does not show the placeholder without measurement', () {
      expect(
        corrector.correct(placeholder, []).battery,
        const BatteryUnknown(),
      );
    });
  });

  group('USB', () {
    test('reuses the last Bluetooth measurement when not charging', () {
      final corrected = corrector.correct(usbXbox(ChargeState.idle), [
        gatt(88, isConnected: false),
      ]);

      expect(
        corrected.battery,
        const BatteryLevel(
          percent: 88,
          chargeState: ChargeState.idle,
          accuracy: BatteryAccuracy.lastMeasured,
        ),
      );
    });

    test('flags the coarse level as approximate while charging', () {
      final corrected = corrector.correct(usbXbox(ChargeState.charging), [
        gatt(88, isConnected: false),
      ]);

      expect(
        corrected.battery,
        const BatteryLevel(
          percent: 100,
          chargeState: ChargeState.charging,
          accuracy: BatteryAccuracy.approximate,
        ),
      );
    });

    test('ignores the Bluetooth measurement when estimation is off', () {
      final corrector = BatteryCorrector(
        reuseBluetoothMeasurement: () => false,
      );

      final corrected = corrector.correct(usbXbox(ChargeState.idle), [
        gatt(88, isConnected: false),
      ]);

      expect(
        corrected.battery,
        const BatteryLevel(
          percent: 100,
          chargeState: ChargeState.idle,
          accuracy: BatteryAccuracy.approximate,
        ),
      );
    });

    test('stays approximate when several pads of the model are paired', () {
      final corrected = corrector.correct(usbXbox(ChargeState.idle), [
        gatt(88, isConnected: false),
        gatt(30, isConnected: false),
      ]);

      expect(
        (corrected.battery as BatteryLevel).accuracy,
        BatteryAccuracy.approximate,
      );
    });
  });

  test('parses vendor and product ids of LE and Classic devices', () {
    expect(
      parseBluetoothHardwareIds(
        r'BTHLEDevice\{00001800-0000-1000-8000-00805f9b34fb}_Dev_VID&02045e_PID&0b13_REV&0523_408e2c4dcaf3\9&293f40a&2&0001',
      ),
      (vendorId: 0x045E, productId: 0x0B13),
    );
    expect(
      parseBluetoothHardwareIds(
        r'BTHENUM\{00001124-0000-1000-8000-00805f9b34fb}_VID&0002054c_PID&0ce6\8&1',
      ),
      (vendorId: 0x054C, productId: 0x0CE6),
    );
  });
}
