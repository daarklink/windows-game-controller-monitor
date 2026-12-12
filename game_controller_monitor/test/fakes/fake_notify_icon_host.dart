import 'package:game_controller_monitor/app/tray/notify_icon_host.dart';

class FakeNotifyIconHost implements NotifyIconHost {
  TrayIconStyle currentStyle = const TrayIconStyle(
    size: 16,
    lightTaskbar: false,
  );
  List<NotifyIconContent> icons = const [];
  bool hideOnClose = false;
  void Function()? styleListener;

  @override
  Future<TrayIconStyle> style() async => currentStyle;

  @override
  set onStyleChanged(void Function()? listener) => styleListener = listener;

  @override
  Future<void> setIcons(List<NotifyIconContent> icons) async =>
      this.icons = icons;

  @override
  Future<void> setHideOnClose(bool hide) async => hideOnClose = hide;
}
