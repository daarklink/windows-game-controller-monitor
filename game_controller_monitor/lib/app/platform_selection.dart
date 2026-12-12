import 'dart:io';

import '../core/platform/app_window.dart';
import '../core/platform/controller_platform.dart';
import '../core/platform/file_revealer.dart';
import '../core/platform/startup_registration.dart';
import '../core/preferences/preferences.dart';
import '../core/windows/shell/windows_file_revealer.dart';
import '../core/windows/startup/windows_startup_registration.dart';
import '../core/windows/storage/windows_app_data.dart';
import '../core/windows/window/windows_app_window.dart';
import '../core/windows/windows_controller_platform.dart';
import '../core/monitoring/monitoring_demand.dart';
import '../presentation/controllers_view_model.dart';
import 'launch_options.dart';
import 'tray/method_channel_notify_icon_host.dart';
import 'tray/notification_area_tray_icon.dart';
import 'tray/tray_app_icon.dart';
import 'tray/tray_icon.dart';

// One function per operating-system service; a Linux version adds a branch
// to each.

ControllerPlatform createControllerPlatform(Preferences preferences) {
  _requireWindows();
  return WindowsControllerPlatform(
    estimateXboxUsbBattery: () => preferences.estimateXboxUsbBattery,
  );
}

File preferencesFile() {
  _requireWindows();
  return WindowsAppData.preferencesFile;
}

StartupRegistration createStartupRegistration() {
  _requireWindows();
  return WindowsStartupRegistration(
    arguments: const [LaunchOptions.backgroundFlag],
  );
}

AppWindow createAppWindow() {
  _requireWindows();
  return WindowsAppWindow();
}

FileRevealer createFileRevealer() {
  _requireWindows();
  return WindowsFileRevealer();
}

TrayIcon createTrayIcon({
  required ControllersViewModel controllers,
  required MonitoringDemand demand,
}) {
  _requireWindows();
  return NotificationAreaTrayIcon(
    controllers: controllers,
    demand: demand,
    host: MethodChannelNotifyIconHost(),
    appIconPath: TrayAppIcon.path,
  );
}

void _requireWindows() {
  if (!Platform.isWindows) {
    throw UnsupportedError(
      'Not implemented on ${Platform.operatingSystem} yet',
    );
  }
}
