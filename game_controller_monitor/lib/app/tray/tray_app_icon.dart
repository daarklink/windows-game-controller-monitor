import 'dart:io';

/// The app icons of the notification area, declared as assets in
/// pubspec.yaml: Flutter copies them next to the executable.
abstract final class TrayAppIcon {
  static String path({required bool lightTaskbar}) {
    final theme = lightTaskbar ? 'clair' : 'sombre';
    final folder = File(Platform.resolvedExecutable).parent.path;
    return '$folder\\data\\flutter_assets\\icons\\tray-theme-$theme.ico';
  }
}
