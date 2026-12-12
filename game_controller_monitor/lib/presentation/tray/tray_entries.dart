import '../../core/models/battery_info.dart';
import '../../core/models/connection_type.dart';
import '../../core/models/game_controller.dart';

/// What the notification area shows: the app icon when no controller is
/// connected, otherwise one icon per controller.
sealed class TrayEntry {
  const TrayEntry(this.tooltip);

  /// Windows truncates it to 127 characters.
  final String tooltip;
}

final class AppTrayEntry extends TrayEntry {
  const AppTrayEntry()
    : super('Game Controller Monitor\nAucune manette connectée');
}

final class ControllerTrayEntry extends TrayEntry {
  ControllerTrayEntry(GameController controller)
    : battery = controller.battery,
      super(
        '${controller.model.name}\n'
        '${_describe(controller.battery)} · '
        '${_connection(controller.connectionType)}',
      );

  final BatteryInfo battery;

  static String _describe(BatteryInfo battery) => switch (battery) {
    BatteryLevel(:final percent, :final chargeState, :final accuracy) => [
      '${accuracy == BatteryAccuracy.approximate ? '≈ ' : ''}$percent %',
      switch (chargeState) {
        ChargeState.charging => 'en charge',
        ChargeState.idle => 'branchée',
        ChargeState.discharging => 'sur batterie',
      },
      if (accuracy == BatteryAccuracy.lastMeasured) 'dernière mesure Bluetooth',
    ].join(' · '),
    NoBattery() => 'sans batterie',
    BatteryUnknown() => 'niveau non communiqué',
  };

  static String _connection(ConnectionType type) => switch (type) {
    ConnectionType.usb => 'USB',
    ConnectionType.bluetooth => 'Bluetooth',
    ConnectionType.wirelessAdapter => 'adaptateur Xbox',
  };
}

abstract final class TrayEntries {
  static List<TrayEntry> of(List<GameController> controllers) =>
      controllers.isEmpty
      ? const [AppTrayEntry()]
      : [for (final controller in controllers) ControllerTrayEntry(controller)];
}
