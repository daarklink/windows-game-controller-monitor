import 'package:flutter_test/flutter_test.dart';
import 'package:game_controller_monitor/core/windows/startup/windows_startup_registration.dart';

void main() {
  test('reads the executable of a quoted start-up command', () {
    expect(
      WindowsStartupRegistration.executableIn(
        r'"C:\Program Files\Game Controller Monitor\GameControllerMonitor.exe" --background',
      ),
      r'C:\Program Files\Game Controller Monitor\GameControllerMonitor.exe',
    );
  });

  test('reads the executable of an unquoted start-up command', () {
    expect(
      WindowsStartupRegistration.executableIn(
        r'C:\Apps\Monitor.exe --background',
      ),
      r'C:\Apps\Monitor.exe',
    );
  });
}
