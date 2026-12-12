import 'package:flutter/material.dart';

import '../core/models/battery_info.dart';

/// Bottom part of a controller card: remaining battery or why it is unknown.
class BatteryPanel extends StatelessWidget {
  const BatteryPanel({super.key, required this.battery});

  final BatteryInfo battery;

  @override
  Widget build(BuildContext context) => switch (battery) {
    BatteryLevel level => BatteryLevelView(level: level),
    NoBattery() => const BatteryMessage(
      icon: Icons.power_outlined,
      text: 'Sans batterie, alimentée par le câble',
    ),
    BatteryUnknown() => const BatteryMessage(
      icon: Icons.battery_unknown_outlined,
      text: 'Niveau de batterie non communiqué',
    ),
  };
}

class BatteryLevelView extends StatelessWidget {
  const BatteryLevelView({super.key, required this.level});

  final BatteryLevel level;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${level.percent} %',
              style: textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            ChargeStateLabel(state: level.chargeState),
          ],
        ),
        const SizedBox(height: 8),
        BatteryGauge(percent: level.percent),
      ],
    );
  }
}

/// Horizontal gauge, animated when the level changes.
class BatteryGauge extends StatelessWidget {
  const BatteryGauge({super.key, required this.percent});

  final int percent;

  static Color colorFor(int percent) => switch (percent) {
    < 20 => const Color(0xFFD32F2F),
    < 50 => const Color(0xFFF9A825),
    _ => const Color(0xFF2E7D32),
  };

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: percent / 100),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) => LinearProgressIndicator(
        value: value,
        minHeight: 8,
        borderRadius: BorderRadius.circular(4),
        color: colorFor(percent),
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
      ),
    );
  }
}

class ChargeStateLabel extends StatelessWidget {
  const ChargeStateLabel({super.key, required this.state});

  final ChargeState state;

  @override
  Widget build(BuildContext context) {
    final (icon, text) = switch (state) {
      ChargeState.charging => (Icons.bolt, 'En charge'),
      ChargeState.idle => (Icons.check_circle_outline, 'Chargée'),
      ChargeState.discharging => (Icons.battery_std_outlined, 'Sur batterie'),
    };
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 4),
        Text(text, style: TextStyle(color: color)),
      ],
    );
  }
}

class BatteryMessage extends StatelessWidget {
  const BatteryMessage({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      children: [
        Icon(icon, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: TextStyle(color: color)),
        ),
      ],
    );
  }
}
