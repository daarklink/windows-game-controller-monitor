import 'preference_values.dart';

/// Where the preferences are persisted.
abstract interface class PreferencesStore {
  /// Never fails: an absent or unreadable store yields the defaults.
  Future<PreferenceValues> load();

  Future<void> save(PreferenceValues values);
}
