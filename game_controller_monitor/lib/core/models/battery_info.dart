enum ChargeState { charging, discharging, idle }

enum BatteryAccuracy {
  measured,

  /// Derived from a coarse level (empty, low, medium, full).
  approximate,

  /// Last value measured over another transport, still valid because the
  /// battery is neither charging nor draining.
  lastMeasured,
}

/// What is known about the power source of a controller.
sealed class BatteryInfo {
  const BatteryInfo();
}

/// The driver or the API does not report the battery of this controller.
final class BatteryUnknown extends BatteryInfo {
  const BatteryUnknown();

  @override
  bool operator ==(Object other) => other is BatteryUnknown;

  @override
  int get hashCode => (BatteryUnknown).hashCode;
}

/// The controller has no battery, e.g. a wired-only pad.
final class NoBattery extends BatteryInfo {
  const NoBattery();

  @override
  bool operator ==(Object other) => other is NoBattery;

  @override
  int get hashCode => (NoBattery).hashCode;
}

final class BatteryLevel extends BatteryInfo {
  const BatteryLevel({
    required this.percent,
    required this.chargeState,
    this.accuracy = BatteryAccuracy.measured,
  });

  final int percent;
  final ChargeState chargeState;
  final BatteryAccuracy accuracy;

  BatteryLevel withAccuracy(BatteryAccuracy accuracy) => BatteryLevel(
    percent: percent,
    chargeState: chargeState,
    accuracy: accuracy,
  );

  @override
  bool operator ==(Object other) =>
      other is BatteryLevel &&
      other.percent == percent &&
      other.chargeState == chargeState &&
      other.accuracy == accuracy;

  @override
  int get hashCode => Object.hash(percent, chargeState, accuracy);

  @override
  String toString() =>
      'BatteryLevel($percent %, ${chargeState.name}, ${accuracy.name})';
}
