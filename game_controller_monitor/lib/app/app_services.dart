import '../core/monitoring/controller_monitor.dart';
import '../core/monitoring/monitoring_demand.dart';
import '../core/platform/app_window.dart';
import '../core/preferences/json_file_preferences_store.dart';
import '../core/preferences/preference_binding.dart';
import '../core/preferences/preferences.dart';
import '../presentation/controllers_view_model.dart';
import '../presentation/settings_view_model.dart';
import 'platform_selection.dart';
import 'preference_effects.dart';
import 'tray/tray_icon.dart';

/// Composition root: creates the long-lived services and wires them.
///
/// The real tray icon will replace [UnavailableTrayIcon] here, observe
/// `monitor.registry` and hold a [MonitoringReason.trayIcon] demand.
class AppServices {
  AppServices._({
    required this.preferences,
    required this.monitor,
    required this.demand,
    required this.window,
    required this.tray,
    required this.controllers,
    required this.settings,
    required this._preferenceEffects,
  });

  static Future<AppServices> create() async {
    final file = preferencesFile();
    final preferences = await Preferences.load(JsonFilePreferencesStore(file));
    final monitor = ControllerMonitor(createControllerPlatform(preferences));
    final tray = UnavailableTrayIcon();
    final controllers = ControllersViewModel();
    monitor.registry.addObserver(controllers);

    return AppServices._(
      preferences: preferences,
      monitor: monitor,
      demand: MonitoringDemand(monitor),
      window: createAppWindow(),
      tray: tray,
      controllers: controllers,
      settings: SettingsViewModel(
        preferences,
        preferencesFilePath: file.path,
        fileRevealer: createFileRevealer(),
      ),
      preferenceEffects: PreferenceEffects.bind(
        preferences: preferences,
        monitor: monitor,
        startup: createStartupRegistration(),
        tray: tray,
      ),
    );
  }

  final Preferences preferences;
  final ControllerMonitor monitor;
  final MonitoringDemand demand;
  final AppWindow window;
  final TrayIcon tray;
  final ControllersViewModel controllers;
  final SettingsViewModel settings;
  final List<PreferenceBinding<bool>> _preferenceEffects;

  void dispose() {
    for (final binding in _preferenceEffects) {
      binding.dispose();
    }
    monitor.registry.removeObserver(controllers);
    monitor.dispose();
    controllers.dispose();
    settings.dispose();
  }
}
