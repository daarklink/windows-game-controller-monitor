import 'dart:developer' as developer;

import '../../core/models/battery_info.dart';
import '../../core/monitoring/monitoring_demand.dart';
import '../../presentation/controllers_view_model.dart';
import '../../presentation/tray/battery_icon_painter.dart';
import '../../presentation/tray/tray_entries.dart';
import 'notify_icon_host.dart';
import 'tray_icon.dart';

typedef BatteryIconRenderer = Future<RgbaBitmap> Function(
  BatteryInfo battery,
  TrayIconStyle style,
);

typedef AppIconPath = String Function({required bool lightTaskbar});

/// One notification area icon per connected controller, or the app icon
/// when none is connected.
///
/// While shown, it keeps the monitoring running, since the window may be
/// hidden, and closing the window only hides it: the app is then left
/// through the icon menu.
class NotificationAreaTrayIcon implements TrayIcon {
  NotificationAreaTrayIcon({
    required this._controllers,
    required this._demand,
    required this._host,
    required this._appIconPath,
    this._renderBattery = BatteryIconPainter.paint,
  });

  final ControllersViewModel _controllers;
  final MonitoringDemand _demand;
  final NotifyIconHost _host;
  final AppIconPath _appIconPath;
  final BatteryIconRenderer _renderBattery;

  bool _shown = false;
  bool _updating = false;
  bool _outdated = false;

  @override
  bool get isShown => _shown;

  @override
  void show() {
    if (_shown) return;
    _shown = true;
    _controllers.addListener(_update);
    _host.onStyleChanged = _update;
    _demand.require(MonitoringReason.trayIcon);
    _guard(_host.setHideOnClose(true));
    _update();
  }

  @override
  void hide() {
    if (!_shown) return;
    _shown = false;
    _controllers.removeListener(_update);
    _host.onStyleChanged = null;
    _demand.release(MonitoringReason.trayIcon);
    _guard(_host.setHideOnClose(false));
    _guard(_host.setIcons(const []));
  }

  /// Rendering is asynchronous: changes arriving meanwhile are coalesced
  /// into one more pass with the latest state.
  Future<void> _update() async {
    if (_updating) {
      _outdated = true;
      return;
    }
    _updating = true;
    try {
      do {
        _outdated = false;
        final icons = await _render();
        if (_shown) await _host.setIcons(icons);
      } while (_outdated && _shown);
    } on Exception catch (error, stackTrace) {
      _log(error, stackTrace);
    } finally {
      _updating = false;
    }
  }

  Future<List<NotifyIconContent>> _render() async {
    final style = await _host.style();
    final entries = TrayEntries.of(_controllers.controllers);
    return Future.wait([
      for (final entry in entries)
        _image(entry, style).then(
          (image) => NotifyIconContent(image: image, tooltip: entry.tooltip),
        ),
    ]);
  }

  Future<NotifyIconImage> _image(TrayEntry entry, TrayIconStyle style) async =>
      switch (entry) {
        AppTrayEntry() => IcoFileImage(
          _appIconPath(lightTaskbar: style.lightTaskbar),
        ),
        ControllerTrayEntry(:final battery) => await _renderBattery(
          battery,
          style,
        ),
      };

  void _guard(Future<void> call) => call.catchError(
    (Object error, StackTrace stackTrace) => _log(error, stackTrace),
  );

  void _log(Object error, StackTrace stackTrace) => developer.log(
    'Notification area update failed',
    name: 'NotificationAreaTrayIcon',
    error: error,
    stackTrace: stackTrace,
  );
}
