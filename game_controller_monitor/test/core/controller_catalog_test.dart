import 'package:flutter_test/flutter_test.dart';
import 'package:game_controller_monitor/core/catalog/controller_catalog.dart';
import 'package:game_controller_monitor/core/models/connection_type.dart';
import 'package:game_controller_monitor/core/models/controller_model.dart';
import 'package:game_controller_monitor/core/windows/connection_type_resolver.dart';

void main() {
  const catalog = ControllerCatalog();
  const connectionTypes = ConnectionTypeResolver(catalog);

  test('identifies known products', () {
    final dualSense = catalog.identify(
      vendorId: 0x054C,
      productId: 0x0CE6,
      reportedName: 'Wireless Controller',
    );

    expect(
      dualSense,
      const ControllerModel(
        family: ControllerFamily.playstation,
        name: 'DualSense',
      ),
    );
  });

  test('falls back to the reported name for unknown products', () {
    final model = catalog.identify(
      vendorId: 0x1234,
      productId: 0x0001,
      reportedName: 'Arcade Stick',
    );

    expect(model.family, ControllerFamily.generic);
    expect(model.name, 'Arcade Stick');
  });

  test('tells Bluetooth from the Xbox Wireless Adapter', () {
    ConnectionType wireless(int productId) => connectionTypes.resolve(
      isWireless: true,
      vendorId: 0x045E,
      productId: productId,
    );

    expect(wireless(0x0B13), ConnectionType.bluetooth);
    expect(wireless(0x0B12), ConnectionType.wirelessAdapter);
  });

  test('a wired controller is connected over USB', () {
    expect(
      connectionTypes.resolve(
        isWireless: false,
        vendorId: 0x045E,
        productId: 0x0B13,
      ),
      ConnectionType.usb,
    );
  });
}
