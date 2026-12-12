import 'battery_info.dart';
import 'connection_type.dart';
import 'controller_connection.dart';
import 'controller_model.dart';

/// A physical controller, as presented to the user.
final class GameController {
  const GameController({
    required this.id,
    required this.model,
    required this.connectionType,
    required this.battery,
  });

  GameController.fromConnection(
    String physicalId,
    ControllerConnection connection,
  ) : this(
        id: physicalId,
        model: connection.model,
        connectionType: connection.type,
        battery: connection.battery,
      );

  /// Identity of the physical controller: it survives a switch between USB
  /// and Bluetooth when both connections could be linked.
  final String id;
  final ControllerModel model;
  final ConnectionType connectionType;
  final BatteryInfo battery;

  @override
  bool operator ==(Object other) =>
      other is GameController &&
      other.id == id &&
      other.model == model &&
      other.connectionType == connectionType &&
      other.battery == battery;

  @override
  int get hashCode => Object.hash(id, model, connectionType, battery);

  @override
  String toString() =>
      'GameController($id, $model, ${connectionType.name}, $battery)';
}
