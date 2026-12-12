import '../models/controller_model.dart';

abstract final class VendorIds {
  static const int microsoft = 0x045E;
  static const int sony = 0x054C;
  static const int nintendo = 0x057E;
}

final class KnownProduct {
  const KnownProduct(this.name, {this.bluetoothVariant = false});

  final String name;

  /// Microsoft gives the Bluetooth flavour of a controller its own product
  /// id, which tells Bluetooth apart from the Xbox Wireless Adapter.
  final bool bluetoothVariant;
}

const Map<int, ControllerFamily> vendorFamilies = {
  VendorIds.microsoft: ControllerFamily.xbox,
  VendorIds.sony: ControllerFamily.playstation,
  VendorIds.nintendo: ControllerFamily.nintendo,
};

const Map<int, Map<int, KnownProduct>> knownProducts = {
  VendorIds.microsoft: {
    0x028E: KnownProduct('Xbox 360'),
    0x02D1: KnownProduct('Xbox One'),
    0x02DD: KnownProduct('Xbox One'),
    0x02E3: KnownProduct('Xbox Elite'),
    0x02EA: KnownProduct('Xbox One S'),
    0x02E0: KnownProduct('Xbox One S', bluetoothVariant: true),
    0x02FD: KnownProduct('Xbox One S', bluetoothVariant: true),
    0x0B00: KnownProduct('Xbox Elite Série 2'),
    0x0B05: KnownProduct('Xbox Elite Série 2', bluetoothVariant: true),
    0x0B22: KnownProduct('Xbox Elite Série 2', bluetoothVariant: true),
    0x0B12: KnownProduct('Xbox Series X|S'),
    0x0B13: KnownProduct('Xbox Series X|S', bluetoothVariant: true),
    0x0B20: KnownProduct('Xbox Series X|S', bluetoothVariant: true),
  },
  VendorIds.sony: {
    0x05C4: KnownProduct('DualShock 4'),
    0x09CC: KnownProduct('DualShock 4'),
    0x0BA0: KnownProduct('DualShock 4'),
    0x0CE6: KnownProduct('DualSense'),
    0x0DF2: KnownProduct('DualSense Edge'),
  },
  VendorIds.nintendo: {
    0x2006: KnownProduct('Joy-Con (G)'),
    0x2007: KnownProduct('Joy-Con (D)'),
    0x2009: KnownProduct('Switch Pro Controller'),
    0x200E: KnownProduct('Joy-Con (paire)'),
  },
};
