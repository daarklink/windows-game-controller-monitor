import 'preference_values.dart';
import 'preferences_store.dart';

typedef PreferencesListener = void Function(PreferenceValues values);

/// The single entry point to read and change the user preferences.
///
/// Each change is written at once through the [PreferencesStore], then
/// announced to the listeners, so the file always mirrors what is applied.
class Preferences {
  Preferences._(this._store, this._values);

  static Future<Preferences> load(PreferencesStore store) async =>
      Preferences._(store, await store.load());

  final PreferencesStore _store;
  PreferenceValues _values;
  final _listeners = <PreferencesListener>{};

  PreferenceValues get values => _values;

  bool get estimateXboxUsbBattery => _values.estimateXboxUsbBattery;

  bool get launchAtStartup => _values.launchAtStartup;

  bool get trayIconEnabled => _values.trayIconEnabled;

  Future<void> setEstimateXboxUsbBattery(bool enabled) =>
      _update(_values.copyWith(estimateXboxUsbBattery: enabled));

  Future<void> setLaunchAtStartup(bool enabled) =>
      _update(_values.copyWith(launchAtStartup: enabled));

  Future<void> setTrayIconEnabled(bool enabled) =>
      _update(_values.copyWith(trayIconEnabled: enabled));

  void addListener(PreferencesListener listener) => _listeners.add(listener);

  void removeListener(PreferencesListener listener) =>
      _listeners.remove(listener);

  Future<void> _update(PreferenceValues next) async {
    if (next == _values) return;
    await _store.save(next);
    _values = next;
    for (final listener in List.of(_listeners)) {
      listener(next);
    }
  }
}
