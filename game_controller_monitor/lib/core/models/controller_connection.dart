import 'battery_info.dart';
import 'connection_type.dart';
import 'controller_model.dart';

/// One transport-level connection of a controller, as reported by the
/// platform. The same physical controller gets a different connection over
/// USB and over Bluetooth.
final class ControllerConnection {
  const ControllerConnection({
    required this.id,
    required this.vendorId,
    required this.productId,
    required this.model,
    required this.type,
    required this.battery,
  });

  /// Stable for this controller on this transport, on this computer.
  final String id;
  final int vendorId;
  final int productId;
  final ControllerModel model;
  final ConnectionType type;
  final BatteryInfo battery;

  ControllerConnection withBattery(BatteryInfo battery) => ControllerConnection(
    id: id,
    vendorId: vendorId,
    productId: productId,
    model: model,
    type: type,
    battery: battery,
  );
}
