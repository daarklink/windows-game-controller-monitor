import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:game_controller_monitor/core/preferences/json_file_preferences_store.dart';
import 'package:game_controller_monitor/core/preferences/preference_binding.dart';
import 'package:game_controller_monitor/core/preferences/preference_values.dart';
import 'package:game_controller_monitor/core/preferences/preferences.dart';
import 'package:game_controller_monitor/core/preferences/preferences_json.dart';

import '../fakes/in_memory_preferences_store.dart';

void main() {
  group('Preferences', () {
    test('saves a change, then notifies the listeners', () async {
      final store = InMemoryPreferencesStore();
      final preferences = await Preferences.load(store);
      final notified = <PreferenceValues>[];
      preferences.addListener(notified.add);

      await preferences.setLaunchAtStartup(true);

      expect(store.saved.launchAtStartup, isTrue);
      expect(preferences.launchAtStartup, isTrue);
      expect(notified.single.launchAtStartup, isTrue);
    });

    test('does nothing when the value is unchanged', () async {
      final store = InMemoryPreferencesStore();
      final preferences = await Preferences.load(store);

      await preferences.setEstimateXboxUsbBattery(true);

      expect(store.saveCount, 0);
    });
  });

  group('PreferencesJson', () {
    test('round-trips every value', () {
      const values = PreferenceValues(
        estimateXboxUsbBattery: false,
        launchAtStartup: true,
        trayIconEnabled: true,
      );

      expect(PreferencesJson.decode(PreferencesJson.encode(values)), values);
    });

    test('falls back to defaults for missing or mistyped keys', () {
      final values = PreferencesJson.decode({
        'launchAtStartup': 'yes',
        'trayIconEnabled': true,
      });

      expect(values, const PreferenceValues(trayIconEnabled: true));
    });
  });

  group('JsonFilePreferencesStore', () {
    late Directory folder;
    late File file;

    setUp(() async {
      folder = await Directory.systemTemp.createTemp('preferences_test');
      file = File('${folder.path}/GameControllerMonitor/preferences.json');
    });

    tearDown(() => folder.delete(recursive: true));

    test('creates the folder and reads back what it wrote', () async {
      final store = JsonFilePreferencesStore(file);

      await store.save(const PreferenceValues(launchAtStartup: true));

      expect(await store.load(), const PreferenceValues(launchAtStartup: true));
    });

    test('uses the defaults when the file is missing or corrupted', () async {
      final store = JsonFilePreferencesStore(file);
      expect(await store.load(), const PreferenceValues());

      await file.parent.create(recursive: true);
      await file.writeAsString('{ not json');

      expect(await store.load(), const PreferenceValues());
    });
  });

  group('PreferenceBinding', () {
    test('applies at once, then only on changes of its value', () async {
      final preferences = await Preferences.load(InMemoryPreferencesStore());
      final applied = <bool>[];
      PreferenceBinding<bool>(
        preferences,
        select: (values) => values.launchAtStartup,
        apply: applied.add,
      );

      await preferences.setTrayIconEnabled(true);
      await preferences.setLaunchAtStartup(true);

      expect(applied, [false, true]);
    });

    test('may apply differently at start-up', () async {
      final preferences = await Preferences.load(
        InMemoryPreferencesStore(const PreferenceValues(launchAtStartup: true)),
      );
      final applied = <String>[];
      PreferenceBinding<bool>(
        preferences,
        select: (values) => values.launchAtStartup,
        apply: (enabled) => applied.add('apply $enabled'),
        applyAtStart: (enabled) => applied.add('start $enabled'),
      );

      await preferences.setLaunchAtStartup(false);

      expect(applied, ['start true', 'apply false']);
    });
  });
}
