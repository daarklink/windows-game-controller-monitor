import '../models/connection_type.dart';
import '../models/controller_connection.dart';

/// Reads, on demand, the controllers connected right now.
abstract interface class ControllerConnectionSource {
  List<ControllerConnection> readConnections();
}

/// Push notification telling that controllers or their batteries may have
/// changed. It carries no payload: the monitor reads a fresh snapshot.
abstract interface class ChangeSignal {
  void start(void Function() onChanged);

  void stop();
}

/// The operating-system half of controller monitoring. Only Windows is
/// implemented; a Linux version would plug in here (udev, sysfs power_supply).
abstract interface class ControllerPlatform {
  ControllerConnectionSource get connections;

  List<ChangeSignal> get changeSignals;

  /// Whether battery changes over [type] arrive through [changeSignals].
  /// Other connections need the fallback refresh.
  bool signalsBatteryChangesOver(ConnectionType type);

  void dispose();
}
