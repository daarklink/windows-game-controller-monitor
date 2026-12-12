import 'package:flutter_test/flutter_test.dart';
import 'package:game_controller_monitor/app/tray/notify_icon_host.dart';
import 'package:game_controller_monitor/core/models/battery_info.dart';
import 'package:game_controller_monitor/presentation/tray/battery_icon_painter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const style = TrayIconStyle(size: 24, lightTaskbar: false);

  /// Pixel at the horizontal centre of the battery, [row] pixels high.
  List<int> batteryPixel(RgbaBitmap bitmap, int row) {
    const x = 3;
    final offset = (row * bitmap.size + x) * 4;
    return bitmap.rgba.sublist(offset, offset + 4);
  }

  test('renders a square bitmap of the requested size', () async {
    final bitmap = await BatteryIconPainter.paint(
      const BatteryLevel(percent: 88, chargeState: ChargeState.discharging),
      style,
    );

    expect(bitmap.size, 24);
    expect(bitmap.rgba.length, 24 * 24 * 4);
  });

  test(
    'fills the battery up to its level, in the colour of the level',
    () async {
      final low = await BatteryIconPainter.paint(
        const BatteryLevel(percent: 10, chargeState: ChargeState.discharging),
        style,
      );
      final high = await BatteryIconPainter.paint(
        const BatteryLevel(percent: 90, chargeState: ChargeState.discharging),
        style,
      );

      // Near the bottom: filled in both, red then green.
      expect(batteryPixel(low, 20), [0xE5, 0x39, 0x35, 0xFF]);
      expect(batteryPixel(high, 20), [0x43, 0xA0, 0x47, 0xFF]);
      // Near the top: only the full battery is filled.
      expect(batteryPixel(low, 6)[3], 0);
      expect(batteryPixel(high, 6), [0x43, 0xA0, 0x47, 0xFF]);
    },
  );

  test('leaves the battery empty when the level is unknown', () async {
    final bitmap = await BatteryIconPainter.paint(
      const BatteryUnknown(),
      style,
    );

    expect(batteryPixel(bitmap, 20)[3], 0);
  });
}
