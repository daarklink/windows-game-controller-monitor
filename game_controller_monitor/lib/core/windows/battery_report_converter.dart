import '../models/battery_info.dart';
import 'winrt/battery_report.dart';
import 'winrt/winrt_interfaces.dart';

/// Converts a WinRT battery report into a [BatteryInfo].
///
/// The report speaks in milliwatt-hours, but its precision depends on the
/// driver behind it: see `BatteryCorrector` for the Xbox cases.
class BatteryReportConverter {
  const BatteryReportConverter();

  BatteryInfo convert(BatteryReport? report) {
    if (report == null) return const BatteryUnknown();

    final status = report.status;
    if (status == BatteryStatus.notPresent) return const NoBattery();

    final remaining = report.remainingCapacityInMilliwattHours;
    final fullCharge = report.fullChargeCapacityInMilliwattHours;
    if (remaining == null || fullCharge == null || fullCharge <= 0) {
      return const BatteryUnknown();
    }

    return BatteryLevel(
      percent: (remaining * 100 / fullCharge).round().clamp(0, 100),
      chargeState: switch (status) {
        BatteryStatus.charging => ChargeState.charging,
        BatteryStatus.idle => ChargeState.idle,
        _ => ChargeState.discharging,
      },
    );
  }
}
