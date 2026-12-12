import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';

import 'preference_values.dart';
import 'preferences_json.dart';
import 'preferences_store.dart';

/// Stores the preferences in a human-readable JSON file.
class JsonFilePreferencesStore implements PreferencesStore {
  JsonFilePreferencesStore(this.file);

  final File file;

  static const _encoder = JsonEncoder.withIndent('  ');

  @override
  Future<PreferenceValues> load() async {
    if (!await file.exists()) return const PreferenceValues();
    try {
      return PreferencesJson.decode(jsonDecode(await file.readAsString()));
    } on Exception catch (error) {
      developer.log(
        'Unreadable preferences file, defaults used',
        name: 'Preferences',
        error: error,
      );
      return const PreferenceValues();
    }
  }

  /// Writes a temporary file then renames it, so that a crash mid-write
  /// never leaves a truncated preferences file.
  @override
  Future<void> save(PreferenceValues values) async {
    await file.parent.create(recursive: true);
    final temporary = File('${file.path}.tmp');
    await temporary.writeAsString(
      '${_encoder.convert(PreferencesJson.encode(values))}\n',
      flush: true,
    );
    await temporary.rename(file.path);
  }
}
