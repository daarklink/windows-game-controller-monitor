typedef HardwareIds = ({int vendorId, int productId});

/// Extracts the vendor and product ids from a Bluetooth device instance id,
/// such as `BTHLEDevice\{…}_Dev_VID&02045e_PID&0b13_REV&0523_…` (LE) or
/// `BTHENUM\{…}_VID&0002045e_PID&0b13\…` (Classic). The digits before the
/// last four of `VID` tell which registry assigned the id, not the vendor.
HardwareIds? parseBluetoothHardwareIds(String instanceId) {
  final match = _vendorProduct.firstMatch(instanceId);
  if (match == null) return null;
  return (
    vendorId: int.parse(match.group(1)!, radix: 16),
    productId: int.parse(match.group(2)!, radix: 16),
  );
}

final _vendorProduct = RegExp(
  r'VID&[0-9A-F]*?([0-9A-F]{4})_PID&([0-9A-F]{4})',
  caseSensitive: false,
);
