import '../../catalog/controller_catalog.dart';
import '../../catalog/known_products.dart';
import '../../models/battery_info.dart';
import '../../models/connection_type.dart';
import '../../models/controller_connection.dart';
import 'bluetooth_battery.dart';

/// Fixes what Windows.Gaming.Input reports about Xbox controller batteries.
///
/// - Bluetooth LE: WGI returns a placeholder (100 of 1000 mWh, a constant
///   10 %). The real level is the GATT measurement Windows shows in Settings.
/// - USB and Xbox Wireless Adapter: the GIP protocol only carries the four
///   XInput levels (empty, low, medium, full), which WGI turns into fake
///   capacities: "full" becomes 1000 of 1000 mWh, so 100 %. No public API
///   gives more. While the pad is plugged but not charging, its battery
///   neither charges nor drains, so the last Bluetooth measurement remains
///   exact; otherwise the level is flagged as approximate.
class BatteryCorrector {
  const BatteryCorrector({
    this.catalog = const ControllerCatalog(),
    this.reuseBluetoothMeasurement = _always,
  });

  final ControllerCatalog catalog;

  /// Read on every correction, so a preference change applies at once.
  final bool Function() reuseBluetoothMeasurement;

  static bool _always() => true;

  bool needsBluetoothData(ControllerConnection connection) =>
      connection.type == ConnectionType.bluetooth || _isXbox(connection);

  ControllerConnection correct(
    ControllerConnection connection,
    List<BluetoothBattery> bluetoothBatteries,
  ) {
    if (connection.type == ConnectionType.bluetooth) {
      return _withGattMeasurement(connection, bluetoothBatteries);
    }
    return _isXbox(connection)
        ? _fromCoarseLevel(connection, bluetoothBatteries)
        : connection;
  }

  ControllerConnection _withGattMeasurement(
    ControllerConnection connection,
    List<BluetoothBattery> batteries,
  ) {
    final candidates = batteries.where(
      (battery) =>
          battery.hardwareIds.vendorId == connection.vendorId &&
          battery.hardwareIds.productId == connection.productId,
    );
    final measured =
        candidates.where((battery) => battery.isConnected).firstOrNull ??
        candidates.firstOrNull;

    if (measured != null) {
      return connection.withBattery(
        BatteryLevel(
          percent: measured.percent,
          chargeState: ChargeState.discharging,
        ),
      );
    }
    return _isXbox(connection)
        ? connection.withBattery(const BatteryUnknown())
        : connection;
  }

  ControllerConnection _fromCoarseLevel(
    ControllerConnection connection,
    List<BluetoothBattery> batteries,
  ) {
    final coarse = connection.battery;
    if (coarse is! BatteryLevel) return connection;

    final canReuseMeasurement =
        reuseBluetoothMeasurement() &&
        connection.type == ConnectionType.usb &&
        coarse.chargeState != ChargeState.charging;
    final lastMeasured = canReuseMeasurement
        ? _lastBluetoothMeasurement(connection, batteries)
        : null;

    return connection.withBattery(
      lastMeasured == null
          ? coarse.withAccuracy(BatteryAccuracy.approximate)
          : BatteryLevel(
              percent: lastMeasured.percent,
              chargeState: coarse.chargeState,
              accuracy: BatteryAccuracy.lastMeasured,
            ),
    );
  }

  /// The Bluetooth flavour of a model has its own product id: devices are
  /// matched by model name. Several paired pads of one model are ambiguous.
  BluetoothBattery? _lastBluetoothMeasurement(
    ControllerConnection connection,
    List<BluetoothBattery> batteries,
  ) {
    final candidates = batteries
        .where((battery) => !battery.isConnected)
        .where((battery) => _sameModel(connection, battery))
        .toList();
    return candidates.length == 1 ? candidates.single : null;
  }

  bool _sameModel(ControllerConnection connection, BluetoothBattery battery) {
    final ids = battery.hardwareIds;
    final model = catalog.identify(
      vendorId: ids.vendorId,
      productId: ids.productId,
      reportedName: '',
    );
    return ids.vendorId == connection.vendorId &&
        model.name == connection.model.name;
  }

  bool _isXbox(ControllerConnection connection) =>
      connection.vendorId == VendorIds.microsoft;
}
