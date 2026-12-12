import '../core/monitoring/controller_monitor.dart';
import '../core/monitoring/monitoring_demand.dart';
import '../presentation/controllers_view_model.dart';
import 'platform_selection.dart';

/// Composition root: creates the long-lived services and wires them.
///
/// A tray icon would be created here too, observing `monitor.registry` and
/// holding a [MonitoringReason.trayIcon] demand.
class AppServices {
  AppServices._({
    required this.monitor,
    required this.demand,
    required this.controllers,
  });

  factory AppServices.create() {
    final monitor = ControllerMonitor(createControllerPlatform());
    final controllers = ControllersViewModel();
    monitor.registry.addObserver(controllers);
    return AppServices._(
      monitor: monitor,
      demand: MonitoringDemand(monitor),
      controllers: controllers,
    );
  }

  final ControllerMonitor monitor;
  final MonitoringDemand demand;
  final ControllersViewModel controllers;

  void dispose() {
    monitor.registry.removeObserver(controllers);
    monitor.dispose();
    controllers.dispose();
  }
}
