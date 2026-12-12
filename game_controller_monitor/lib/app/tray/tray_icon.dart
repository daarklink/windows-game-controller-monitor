/// Presence in the notification area, switched by the `trayIconEnabled`
/// preference.
abstract interface class TrayIcon {
  bool get isShown;

  void show();

  void hide();
}
