import '../ffi/devprop_types.dart';

/// A `DEVPROPKEY`: property set GUID plus property id.
final class DevicePropertyKey {
  const DevicePropertyKey(this.formatId, this.propertyId);

  /// Lowercase canonical GUID.
  final String formatId;
  final int propertyId;

  void writeTo(DevPropKey target) {
    target.formatId.setFrom(formatId);
    target.propertyId = propertyId;
  }

  bool matches(DevPropKey native) =>
      native.propertyId == propertyId &&
      native.formatId.toCanonicalString() == formatId;

  @override
  bool operator ==(Object other) =>
      other is DevicePropertyKey &&
      other.formatId == formatId &&
      other.propertyId == propertyId;

  @override
  int get hashCode => Object.hash(formatId, propertyId);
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

  static const children = DevicePropertyKey(
    '4340a6c5-93fa-4706-972c-7b648008a5a7',
    9,
  );

  /// Undocumented: false while a paired Bluetooth device is switched off.
  static const isConnected = DevicePropertyKey(
    '83da6326-97a6-4088-9453-a1923f573b29',
    15,
  );

  /// Battery percentage Windows reads from the GATT Battery Service of
  /// Bluetooth devices, the one shown in Settings. Not named in the SDK.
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
