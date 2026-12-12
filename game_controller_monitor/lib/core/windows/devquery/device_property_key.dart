import '../ffi/devquery_bindings.dart';

/// A `DEVPROPKEY`: property set GUID plus property id.
final class DevicePropertyKey {
  const DevicePropertyKey(this.formatId, this.propertyId);

  final String formatId;
  final int propertyId;

  void writeTo(DevPropKey target) {
    target.formatId.setFrom(formatId);
    target.propertyId = propertyId;
  }
}

abstract final class DevicePropertyKeys {
  static const interfaceEnabled = DevicePropertyKey(
    '026e516e-b814-414b-83cd-856d6fef4822',
    3,
  );

  static const interfaceClassGuid = DevicePropertyKey(
    '026e516e-b814-414b-83cd-856d6fef4822',
    4,
  );

  /// Battery percentage Windows keeps up to date for Bluetooth devices, the
  /// one shown in Settings. Not named in the public SDK headers.
  static const bluetoothBatteryLevel = DevicePropertyKey(
    '104ea319-6ee2-4701-bd47-8ddbf425bbe5',
    2,
  );
}

abstract final class DeviceInterfaceClasses {
  static const hid = '4d1e55b2-f16f-11cf-88cb-001111000030';

  /// Xbox controllers plugged over USB, driven by the GIP protocol.
  static const xboxGip = '020bc73c-0dca-4ee3-96d5-ab006ada5938';
}
