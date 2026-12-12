import '../catalog/controller_catalog.dart';
import '../models/controller_connection.dart';
import 'battery_report_converter.dart';
import 'connection_type_resolver.dart';
import 'winrt/raw_game_controller.dart';

/// Translates a Windows.Gaming.Input controller into the domain model.
class RawGameControllerMapper {
  const RawGameControllerMapper({
    this.catalog = const ControllerCatalog(),
    this.batteryReports = const BatteryReportConverter(),
  });

  final ControllerCatalog catalog;
  final BatteryReportConverter batteryReports;

  ConnectionTypeResolver get _connectionTypes =>
      ConnectionTypeResolver(catalog);

  /// [fallbackId] is used if Windows provides no persistent identifier.
  ControllerConnection map(
    RawGameController controller, {
    required String fallbackId,
  }) {
    final vendorId = controller.vendorId;
    final productId = controller.productId;
    final id = controller.nonRoamableId;

    return ControllerConnection(
      id: id.isEmpty ? fallbackId : id,
      vendorId: vendorId,
      productId: productId,
      model: catalog.identify(
        vendorId: vendorId,
        productId: productId,
        reportedName: controller.displayName,
      ),
      type: _connectionTypes.resolve(
        isWireless: controller.isWireless,
        vendorId: vendorId,
        productId: productId,
      ),
      battery: batteryReports.convert(controller.tryGetBatteryReport()),
    );
  }
}
