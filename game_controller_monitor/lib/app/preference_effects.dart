import 'dart:developer' as developer;

import '../core/monitoring/controller_monitor.dart';
import '../core/platform/startup_registration.dart';
import '../core/preferences/preference_binding.dart';
import '../core/preferences/preferences.dart';
import 'tray/tray_icon.dart';

/// What each preference changes outside the preferences file.
abstract final class PreferenceEffects {
  static List<PreferenceBinding<bool>> bind({
    required Preferences preferences,
    required ControllerMonitor monitor,
    required StartupRegistration startup,
    required TrayIcon tray,
  }) => [
    // The battery correction reads the preference itself: redraw at once.
    PreferenceBinding(
      preferences,
      select: (values) => values.estimateXboxUsbBattery,
      apply: (_) => monitor.refresh(),
      applyNow: false,
    ),
    PreferenceBinding(
      preferences,
      select: (values) => values.launchAtStartup,
      apply: (enabled) => _logFailure(
        'Start-up registration',
        enabled ? startup.enable : startup.disable,
      ),
      applyAtStart: (enabled) => _logFailure(
        'Start-up registration',
        enabled ? startup.repair : startup.disable,
      ),
    ),
    PreferenceBinding(
      preferences,
      select: (values) => values.trayIconEnabled,
      apply: (enabled) => enabled ? tray.show() : tray.hide(),
    ),
  ];

  /// The preference stays saved even if the system refuses the change.
  static void _logFailure(String operation, void Function() action) {
    try {
      action();
    } on Exception catch (error, stackTrace) {
      developer.log(
        '$operation failed',
        name: 'PreferenceEffects',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
