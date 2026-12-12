import 'package:game_controller_monitor/core/models/battery_info.dart';
import 'package:game_controller_monitor/core/models/connection_type.dart';
import 'package:game_controller_monitor/core/models/controller_connection.dart';
import 'package:game_controller_monitor/core/models/controller_model.dart';

const xboxSeries = ControllerModel(
  family: ControllerFamily.xbox,
  name: 'Xbox Series X|S',
);

ControllerConnection xboxConnection(
  String id,
  ConnectionType type, {
  BatteryInfo battery = const BatteryLevel(
    percent: 80,
    chargeState: ChargeState.discharging,
  ),
}) => ControllerConnection(
  id: id,
  vendorId: 0x045E,
  productId: 0x0B13,
  model: xboxSeries,
  type: type,
  battery: battery,
);
