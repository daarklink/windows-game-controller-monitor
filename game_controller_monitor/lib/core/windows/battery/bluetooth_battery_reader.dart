import '../devquery/device_object.dart';
import '../devquery/device_objects.dart';
import '../devquery/device_property_key.dart';
import '../devquery/device_query_filter.dart';
import '../ffi/devprop_types.dart';
import 'bluetooth_battery.dart';
import 'hardware_ids.dart';

/// Reads the battery levels Windows gets from the GATT Battery Service of
/// Bluetooth devices: the values shown in the Bluetooth settings.
class BluetoothBatteryReader {
  const BluetoothBatteryReader();

  static const _properties = [
    DevicePropertyKeys.bluetoothBatteryLevel,
    DevicePropertyKeys.children,
    DevicePropertyKeys.isConnected,
  ];

  List<BluetoothBattery> read() {
    final devices = DeviceObjects.get(
      objectType: DevObjectType.device,
      filters: const [
        DeviceQueryFilter.exists(DevicePropertyKeys.bluetoothBatteryLevel),
      ],
      properties: _properties,
    );
    return devices.map(_toBattery).nonNulls.toList();
  }

  /// The ids sit in the instance ids of the device's GATT service children.
  BluetoothBattery? _toBattery(DeviceObject device) {
    final percent = device.byte(DevicePropertyKeys.bluetoothBatteryLevel);
    final hardwareIds = device
        .stringList(DevicePropertyKeys.children)
        .map(parseBluetoothHardwareIds)
        .nonNulls
        .firstOrNull;
    if (percent == null || hardwareIds == null) return null;

    return BluetoothBattery(
      hardwareIds: hardwareIds,
      percent: percent.clamp(0, 100),
      isConnected: device.boolean(DevicePropertyKeys.isConnected) ?? true,
    );
  }
}
