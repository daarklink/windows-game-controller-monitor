import '../ffi/com_object.dart';
import 'winrt_interfaces.dart';

/// Read-only view over a `Windows.Devices.Power.BatteryReport`.
class BatteryReport {
  BatteryReport(this._report, this._scope);

  final ComObject _report;
  final ComScope _scope;

  /// One of the [BatteryStatus] constants.
  int get status => _report.getInt32(IBatteryReport.status);

  int? get remainingCapacityInMilliwattHours =>
      _optionalInt(IBatteryReport.remainingCapacityInMilliwattHours);

  int? get fullChargeCapacityInMilliwattHours =>
      _optionalInt(IBatteryReport.fullChargeCapacityInMilliwattHours);

  int? _optionalInt(int slot) {
    final reference = _scope.adopt(_report.getObject(slot));
    return reference?.getInt32(IReferenceInt32.value);
  }
}
