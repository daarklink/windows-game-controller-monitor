import 'package:flutter/services.dart';

import 'notify_icon_host.dart';

class MethodChannelNotifyIconHost implements NotifyIconHost {
  MethodChannelNotifyIconHost() {
    _channel.setMethodCallHandler(_onNativeCall);
  }

  static const _channel = MethodChannel('game_controller_monitor/notify_icons');

  void Function()? _onStyleChanged;

  @override
  set onStyleChanged(void Function()? listener) => _onStyleChanged = listener;

  @override
  Future<TrayIconStyle> style() async {
    final style = await _channel.invokeMapMethod<String, Object?>('style');
    return TrayIconStyle(
      size: style!['size']! as int,
      lightTaskbar: style['lightTaskbar']! as bool,
    );
  }

  @override
  Future<void> setIcons(List<NotifyIconContent> icons) =>
      _channel.invokeMethod('setIcons', [
        for (final icon in icons)
          {
            'tooltip': icon.tooltip,
            ...switch (icon.image) {
              IcoFileImage(:final path) => {'iconPath': path},
              RgbaBitmap(:final size, :final rgba) => {
                'width': size,
                'height': size,
                'rgba': rgba,
              },
            },
          },
      ]);

  @override
  Future<void> setHideOnClose(bool hide) =>
      _channel.invokeMethod('setHideOnClose', hide);

  Future<void> _onNativeCall(MethodCall call) async {
    if (call.method == 'styleChanged') _onStyleChanged?.call();
  }
}
