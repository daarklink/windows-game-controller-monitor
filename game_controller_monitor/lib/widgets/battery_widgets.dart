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
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  level.accuracy == BatteryAccuracy.approximate
                      ? '≈ ${level.percent} %'
                      : '${level.percent} %',
                  style: textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            ChargeStateLabel(state: level.chargeState),
          ],
        ),
        const SizedBox(height: 8),
        BatteryGauge(percent: level.percent),
        if (BatteryAccuracyNote.noteFor(level.accuracy) case final note?) ...[
          const SizedBox(height: 6),
          BatteryAccuracyNote(note: note),
        ],
      ],
    );
  }
}

/// Flags a level that was not measured just now; the tooltip says why.
class BatteryAccuracyNote extends StatelessWidget {
  const BatteryAccuracyNote({super.key, required this.note});

  final ({String label, String explanation}) note;

  static ({String label, String explanation})? noteFor(
    BatteryAccuracy accuracy,
  ) => switch (accuracy) {
    BatteryAccuracy.measured => null,
    BatteryAccuracy.approximate => (
      label: 'Niveau approximatif',
      explanation:
          'Sans Bluetooth, la manette ne transmet que 4 paliers '
          '(vide, faible, moyen, plein).',
    ),
    BatteryAccuracy.lastMeasured => (
      label: 'Dernière mesure Bluetooth',
      explanation:
          'Aucune mesure exacte n\'est disponible en USB. Branchée sans '
          'recharge, la batterie ne varie pas : la dernière mesure '
          'Bluetooth reste valable.',
    ),
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    return Tooltip(
      message: note.explanation,
      child: Row(
        children: [
          Icon(Icons.info_outline, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            note.label,
            style: theme.textTheme.bodySmall?.copyWith(color: color),
          ),
        ],
      ),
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
      ChargeState.idle => (Icons.power_outlined, 'Branchée'),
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
