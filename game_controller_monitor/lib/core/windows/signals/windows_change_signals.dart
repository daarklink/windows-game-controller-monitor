import '../../platform/controller_platform.dart';
import '../devquery/device_property_key.dart';
import '../devquery/device_query.dart';
import '../devquery/device_query_filter.dart';
import '../ffi/devquery_bindings.dart';
import 'device_query_signal.dart';

abstract final class WindowsChangeSignals {
  /// Fires when a controller is plugged, unplugged, connected or
  /// disconnected: HID game controllers on any bus, Xbox pads over USB (GIP).
  static ChangeSignal controllerArrivals() => DeviceQuerySignal(
    DeviceQuery(
      objectType: DevObjectType.deviceInterface,
      filters: DeviceQueryFilter.allOf([
        const DeviceQueryFilter.isTrue(DevicePropertyKeys.interfaceEnabled),
        ...DeviceQueryFilter.anyOf(const [
          DeviceQueryFilter.equalsGuid(
            DevicePropertyKeys.interfaceClassGuid,
            DeviceInterfaceClasses.hid,
          ),
          DeviceQueryFilter.equalsGuid(
            DevicePropertyKeys.interfaceClassGuid,
            DeviceInterfaceClasses.xboxGip,
          ),
        ]),
      ]),
    ),
  );

  /// Fires when Windows updates the battery level it tracks for a Bluetooth
  /// device. Windows.Gaming.Input itself has no battery-changed event.
  static ChangeSignal bluetoothBatteryLevels() => DeviceQuerySignal(
    DeviceQuery(
      objectType: DevObjectType.device,
      filters: const [
        DeviceQueryFilter.exists(DevicePropertyKeys.bluetoothBatteryLevel),
      ],
      watchedProperties: const [DevicePropertyKeys.bluetoothBatteryLevel],
    ),
  );
}
