/// Icon in the notification area. The real implementation is still to come
/// (see docs/evolutions.md); the preference and its wiring already exist.
abstract interface class TrayIcon {
  bool get isShown;

  void show();

  void hide();
}

class UnavailableTrayIcon implements TrayIcon {
  @override
  bool get isShown => false;

  @override
  void show() {}

  @override
  void hide() {}
}
