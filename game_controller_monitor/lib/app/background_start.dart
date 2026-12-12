import '../core/platform/app_window.dart';
import 'tray/tray_icon.dart';

/// Puts the window away when the session launches the app at sign-in.
///
/// A hidden window is only reachable through the tray icon: without it, the
/// window goes to the taskbar, minimised. Minimised, the window is reported
/// as hidden to Flutter, so controller monitoring stays off until opened.
abstract final class BackgroundStart {
  static void apply({required AppWindow window, required TrayIcon tray}) {
    if (tray.isShown) {
      window.hide();
    } else {
      window.minimize();
    }
  }
}
