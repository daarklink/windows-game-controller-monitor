import 'dart:io';

import '../core/platform/controller_platform.dart';
import '../core/windows/windows_controller_platform.dart';

ControllerPlatform createControllerPlatform() {
  if (Platform.isWindows) return WindowsControllerPlatform();
  throw UnsupportedError(
    'Controller monitoring is not implemented on ${Platform.operatingSystem}',
  );
}
