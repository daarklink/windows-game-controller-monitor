// IIDs and vtable slots copied from the Windows SDK headers
// `windows.gaming.input.h`, `windows.devices.power.h` and
// `windows.foundation.collections.h`. Slots 0 to 5 belong to IUnknown and
// IInspectable, so the methods of every WinRT interface start at slot 6.

abstract final class IRawGameControllerStatics {
  static const iid = 'eb8d0792-e95a-4b19-afc7-0a59f8bf759e';
  static const runtimeClass = 'Windows.Gaming.Input.RawGameController';
  static const rawGameControllers = 10;
}

/// `IVectorView<T>`, whatever `T` is.
abstract final class IVectorView {
  static const getAt = 6;
  static const size = 7;
}

abstract final class IRawGameController {
  static const hardwareProductId = 9;
  static const hardwareVendorId = 10;
}

abstract final class IRawGameController2 {
  static const iid = '43c0c035-bb73-4756-a787-3ed6bea617bd';
  static const nonRoamableId = 7;
  static const displayName = 8;
}

abstract final class IGameController {
  static const iid = '1baf6522-5f64-42c5-8267-b9fe2215bfbd';
  static const isWireless = 13;
}

abstract final class IGameControllerBatteryInfo {
  static const iid = 'dcecc681-3963-4da6-955d-553f3b6f6161';
  static const tryGetBatteryReport = 6;
}

abstract final class IBatteryReport {
  static const fullChargeCapacityInMilliwattHours = 8;
  static const remainingCapacityInMilliwattHours = 9;
  static const status = 10;
}

/// `IReference<int>`, the WinRT nullable integer.
abstract final class IReferenceInt32 {
  static const value = 6;
}

/// `Windows.System.Power.BatteryStatus`.
abstract final class BatteryStatus {
  static const notPresent = 0;
  static const discharging = 1;
  static const idle = 2;
  static const charging = 3;
}
