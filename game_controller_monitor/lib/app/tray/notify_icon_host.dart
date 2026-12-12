import 'dart:typed_data';

/// What the notification area expects: icon size in pixels, and whether the
/// taskbar is light (dark icons) or dark (light icons).
final class TrayIconStyle {
  const TrayIconStyle({required this.size, required this.lightTaskbar});

  final int size;
  final bool lightTaskbar;
}

sealed class NotifyIconImage {
  const NotifyIconImage();
}

final class IcoFileImage extends NotifyIconImage {
  const IcoFileImage(this.path);

  final String path;
}

/// Square image of straight (not premultiplied) RGBA pixels.
final class RgbaBitmap extends NotifyIconImage {
  const RgbaBitmap({required this.size, required this.rgba});

  final int size;
  final Uint8List rgba;
}

final class NotifyIconContent {
  const NotifyIconContent({required this.image, required this.tooltip});

  final NotifyIconImage image;
  final String tooltip;
}

/// The notification area, as the native runner exposes it
/// (`windows/runner/notify_icon_host.cpp`).
abstract interface class NotifyIconHost {
  Future<TrayIconStyle> style();

  /// Called when the taskbar theme or the display scale changes.
  set onStyleChanged(void Function()? listener);

  /// Replaces every icon. Each position keeps the same system slot, so the
  /// "always show" choice of the user sticks to it.
  Future<void> setIcons(List<NotifyIconContent> icons);

  /// When true, closing the window hides it instead of quitting.
  Future<void> setHideOnClose(bool hide);
}
