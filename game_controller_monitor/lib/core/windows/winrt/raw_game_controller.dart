import '../ffi/com_object.dart';
import 'battery_report.dart';
import 'winrt_interfaces.dart';

/// Read-only view over a `Windows.Gaming.Input.RawGameController`.
///
/// Every interface obtained here is released with [_scope].
class RawGameController {
  RawGameController(this._controller, this._scope);

  final ComObject _controller;
  final ComScope _scope;

  int get vendorId =>
      _controller.getUint16(IRawGameController.hardwareVendorId);

  int get productId =>
      _controller.getUint16(IRawGameController.hardwareProductId);

  /// Persistent identifier of this controller on this PC. It differs between
  /// the USB and Bluetooth connections of the same controller.
  String get nonRoamableId =>
      _interface(IRawGameController2.iid)
          .getString(IRawGameController2.nonRoamableId);

  String get displayName =>
      _interface(IRawGameController2.iid)
          .getString(IRawGameController2.displayName);

  bool get isWireless =>
      _interface(IGameController.iid).getBoolean(IGameController.isWireless);

  /// Null when the controller does not report its battery.
  BatteryReport? tryGetBatteryReport() {
    final batteryInfo = _scope.adopt(
      _controller.queryInterface(IGameControllerBatteryInfo.iid),
    );
    final report = _scope.adopt(
      batteryInfo?.getObject(IGameControllerBatteryInfo.tryGetBatteryReport),
    );
    return report == null ? null : BatteryReport(report, _scope);
  }

  ComObject _interface(String iid) {
    final object = _scope.adopt(_controller.queryInterface(iid));
    if (object == null) {
      throw UnsupportedError('RawGameController does not implement $iid');
    }
    return object;
  }
}
