import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import '../../app/tray/notify_icon_host.dart';
import '../../core/models/battery_info.dart';

/// Draws the notification area icon of a controller: a vertical battery
/// filled to its level, with the percentage beside it.
///
/// Drawn at the exact size of the notification area rather than scaled
/// down, so the digits stay sharp.
abstract final class BatteryIconPainter {
  static const _low = Color(0xFFE53935);
  static const _medium = Color(0xFFFB8C00);
  static const _high = Color(0xFF43A047);

  static Future<RgbaBitmap> paint(
    BatteryInfo battery,
    TrayIconStyle style,
  ) async {
    final size = style.size.toDouble();
    final foreground = style.lightTaskbar
        ? const Color(0xFF1B1B1B)
        : const Color(0xFFFFFFFF);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    final batteryWidth = math.max(5.0, (size * 0.3).roundToDouble());
    _paintBattery(canvas, Size(batteryWidth, size), battery, foreground);
    final labelLeft = batteryWidth + math.max(1.0, size * 0.06);
    _paintLabel(
      canvas,
      Rect.fromLTRB(labelLeft, 0, size, size),
      _label(battery),
      foreground,
    );

    final picture = recorder.endRecording();
    final image = await picture.toImage(style.size, style.size);
    final pixels = await image.toByteData(
      format: ui.ImageByteFormat.rawStraightRgba,
    );
    picture.dispose();
    image.dispose();
    return RgbaBitmap(size: style.size, rgba: pixels!.buffer.asUint8List());
  }

  static void _paintBattery(
    Canvas canvas,
    Size area,
    BatteryInfo battery,
    Color foreground,
  ) {
    // Whole pixels everywhere, so the edges stay sharp at this size.
    final stroke = math.max(1.0, (area.height / 16).floorToDouble());
    final tipHeight = math.max(1.0, (area.height * 0.1).roundToDouble());
    final tipWidth = (area.width * 0.5).roundToDouble();
    canvas.drawRect(
      Rect.fromLTWH((area.width - tipWidth) / 2, 0, tipWidth, tipHeight),
      Paint()..color = foreground,
    );
    final body = Rect.fromLTRB(0, tipHeight, area.width, area.height);
    canvas.drawRect(
      body.deflate(stroke / 2),
      Paint()
        ..color = foreground
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );

    if (battery is! BatteryLevel) return;
    final inside = body.deflate(stroke + 1);
    final percent = battery.percent.clamp(0, 100);
    final filled = percent == 0
        ? 0.0
        : math.max(1.0, (inside.height * percent / 100).roundToDouble());
    canvas.drawRect(
      Rect.fromLTRB(
        inside.left,
        inside.bottom - filled,
        inside.right,
        inside.bottom,
      ),
      Paint()..color = _fillColor(battery.percent),
    );
  }

  /// Same thresholds as the gauge of the cards.
  static Color _fillColor(int percent) => percent < 20
      ? _low
      : percent < 50
      ? _medium
      : _high;

  static String _label(BatteryInfo battery) => switch (battery) {
    BatteryLevel(:final percent) => '$percent',
    NoBattery() => '–',
    BatteryUnknown() => '?',
  };

  /// As large as the area allows: "100" gets smaller digits than "88".
  static void _paintLabel(Canvas canvas, Rect area, String label, Color color) {
    TextPainter layout(double fontSize) => TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
          height: 1,
          letterSpacing: -fontSize * 0.06,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final fullSize = area.height * 0.8;
    var painter = layout(fullSize);
    if (painter.width > area.width) {
      final fitted = fullSize * area.width / painter.width;
      painter.dispose();
      painter = layout(fitted);
    }
    painter.paint(
      canvas,
      Offset(
        area.left + (area.width - painter.width) / 2,
        area.top + (area.height - painter.height) / 2,
      ),
    );
    painter.dispose();
  }
}
