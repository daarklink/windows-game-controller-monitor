import 'package:flutter/foundation.dart';

import '../core/platform/file_revealer.dart';
import '../core/preferences/preference_values.dart';
import '../core/preferences/preferences.dart';

/// Exposes the preferences to the settings page as a [Listenable].
class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel(
    this._preferences, {
    required this.preferencesFilePath,
    required this._fileRevealer,
  }) {
    _preferences.addListener(_onPreferencesChanged);
  }

  final Preferences _preferences;
  final FileRevealer _fileRevealer;
  final String preferencesFilePath;

  Future<void> revealPreferencesFile() =>
      _fileRevealer.reveal(preferencesFilePath);

  PreferenceValues get values => _preferences.values;

  Future<void> setEstimateXboxUsbBattery(bool enabled) =>
      _preferences.setEstimateXboxUsbBattery(enabled);

  Future<void> setLaunchAtStartup(bool enabled) =>
      _preferences.setLaunchAtStartup(enabled);

  Future<void> setTrayIconEnabled(bool enabled) =>
      _preferences.setTrayIconEnabled(enabled);

  void _onPreferencesChanged(PreferenceValues _) => notifyListeners();

  @override
  void dispose() {
    _preferences.removeListener(_onPreferencesChanged);
    super.dispose();
  }
}
