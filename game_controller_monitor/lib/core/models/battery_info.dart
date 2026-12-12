enum ChargeState { charging, discharging, idle }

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
  const BatteryLevel({required this.percent, required this.chargeState});

  final int percent;
  final ChargeState chargeState;

  @override
  bool operator ==(Object other) =>
      other is BatteryLevel &&
      other.percent == percent &&
      other.chargeState == chargeState;

  @override
  int get hashCode => Object.hash(percent, chargeState);

  @override
  String toString() => 'BatteryLevel($percent %, ${chargeState.name})';
}
