import 'preference_values.dart';

/// JSON layout of the preferences file, described in docs/preferences.md.
///
/// Reading is lenient: a missing or mistyped key falls back to its default,
/// so an older, newer or hand-edited file never prevents the app from
/// starting.
abstract final class PreferencesJson {
  static const schemaVersion = 1;

  static const _schemaVersionKey = 'schemaVersion';
  static const _estimateXboxUsbBatteryKey = 'estimateXboxUsbBattery';
  static const _launchAtStartupKey = 'launchAtStartup';
  static const _trayIconEnabledKey = 'trayIconEnabled';

  static Map<String, Object> encode(PreferenceValues values) => {
    _schemaVersionKey: schemaVersion,
    _estimateXboxUsbBatteryKey: values.estimateXboxUsbBattery,
    _launchAtStartupKey: values.launchAtStartup,
    _trayIconEnabledKey: values.trayIconEnabled,
  };

  static PreferenceValues decode(Object? json) {
    const defaults = PreferenceValues();
    if (json is! Map<String, Object?>) return defaults;

    bool read(String key, bool fallback) => switch (json[key]) {
      final bool value => value,
      _ => fallback,
    };

    return PreferenceValues(
      estimateXboxUsbBattery: read(
        _estimateXboxUsbBatteryKey,
        defaults.estimateXboxUsbBattery,
      ),
      launchAtStartup: read(_launchAtStartupKey, defaults.launchAtStartup),
      trayIconEnabled: read(_trayIconEnabledKey, defaults.trayIconEnabled),
    );
  }
}
