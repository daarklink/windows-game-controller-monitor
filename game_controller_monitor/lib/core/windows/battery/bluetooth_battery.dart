import 'hardware_ids.dart';

/// Battery level Windows read from the GATT Battery Service of a Bluetooth
/// device. A switched-off device keeps its last measured level.
final class BluetoothBattery {
  const BluetoothBattery({
    required this.hardwareIds,
    required this.percent,
    required this.isConnected,
  });

  final HardwareIds hardwareIds;
  final int percent;
  final bool isConnected;
}
