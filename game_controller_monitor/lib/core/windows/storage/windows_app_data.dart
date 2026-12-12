import 'dart:io';

/// The per-user data folder, `%APPDATA%\GameControllerMonitor`.
///
/// Unlike the installation folder under Program Files, it is writable without
/// administrator rights and survives updates of the application.
abstract final class WindowsAppData {
  static const folderName = 'GameControllerMonitor';
  static const preferencesFileName = 'preferences.json';

  static Directory get directory {
    final roamingAppData = Platform.environment['APPDATA'];
    if (roamingAppData == null || roamingAppData.isEmpty) {
      throw StateError('%APPDATA% is not defined');
    }
    return Directory('$roamingAppData\\$folderName');
  }

  static File get preferencesFile =>
      File('${directory.path}\\$preferencesFileName');
}
