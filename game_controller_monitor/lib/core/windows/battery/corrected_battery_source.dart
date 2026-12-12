import '../../models/controller_connection.dart';
import '../../platform/controller_platform.dart';
import 'battery_corrector.dart';
import 'bluetooth_battery_reader.dart';

/// Decorates a source with the corrections of [BatteryCorrector].
class CorrectedBatterySource implements ControllerConnectionSource {
  CorrectedBatterySource(
    this._inner, {
    this.reader = const BluetoothBatteryReader(),
    this.corrector = const BatteryCorrector(),
  });

  final ControllerConnectionSource _inner;
  final BluetoothBatteryReader reader;
  final BatteryCorrector corrector;

  @override
  List<ControllerConnection> readConnections() {
    final connections = _inner.readConnections();
    if (!connections.any(corrector.needsBluetoothData)) return connections;

    final bluetoothBatteries = reader.read();
    return [
      for (final connection in connections)
        corrector.correct(connection, bluetoothBatteries),
    ];
  }
}
