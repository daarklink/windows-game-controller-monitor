import 'package:game_controller_monitor/core/preferences/preference_values.dart';
import 'package:game_controller_monitor/core/preferences/preferences_store.dart';

class InMemoryPreferencesStore implements PreferencesStore {
  InMemoryPreferencesStore([this.saved = const PreferenceValues()]);

  PreferenceValues saved;
  int saveCount = 0;

  @override
  Future<PreferenceValues> load() async => saved;

  @override
  Future<void> save(PreferenceValues values) async {
    saved = values;
    saveCount++;
  }
}
