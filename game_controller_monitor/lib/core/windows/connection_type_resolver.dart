import '../catalog/controller_catalog.dart';
import '../catalog/known_products.dart';
import '../models/connection_type.dart';

/// Deduces the transport from what Windows.Gaming.Input exposes: a wireless
/// flag only, without telling Bluetooth from the Xbox Wireless Adapter.
class ConnectionTypeResolver {
  const ConnectionTypeResolver(this._catalog);

  final ControllerCatalog _catalog;

  ConnectionType resolve({
    required bool isWireless,
    required int vendorId,
    required int productId,
  }) {
    if (!isWireless) return ConnectionType.usb;
    if (vendorId != VendorIds.microsoft) return ConnectionType.bluetooth;

    // Through the adapter, an Xbox controller keeps its USB product id.
    return _catalog.isBluetoothVariant(vendorId: vendorId, productId: productId)
        ? ConnectionType.bluetooth
        : ConnectionType.wirelessAdapter;
  }
}
