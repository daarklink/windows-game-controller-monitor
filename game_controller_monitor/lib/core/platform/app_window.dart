/// The native window hosting the application.
abstract interface class AppWindow {
  /// Minimised in the taskbar, without taking the focus.
  void minimize();

  /// Gone from the taskbar too: for the future tray icon.
  void hide();

  void restore();
}
