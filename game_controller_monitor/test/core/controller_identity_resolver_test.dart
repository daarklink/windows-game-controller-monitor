import 'package:flutter_test/flutter_test.dart';
import 'package:game_controller_monitor/core/identity/controller_identity_resolver.dart';
import 'package:game_controller_monitor/core/models/connection_type.dart';

import 'test_fixtures.dart';

void main() {
  late DateTime now;
  late ControllerIdentityResolver resolver;

  setUp(() {
    now = DateTime(2026, 12, 12, 20);
    resolver = ControllerIdentityResolver(clock: () => now);
  });

  test('a lone connection is its own physical controller', () {
    final ids = resolver.resolve([
      xboxConnection('bt', ConnectionType.bluetooth),
    ]);

    expect(ids, {'bt': 'bt'});
  });

  test('links a USB connection that replaces a Bluetooth one', () {
    resolver.resolve([xboxConnection('bt', ConnectionType.bluetooth)]);
    now = now.add(const Duration(seconds: 2));

    final ids = resolver.resolve([xboxConnection('usb', ConnectionType.usb)]);

    expect(ids, {'usb': 'bt'});
  });

  test('links the handover when both changes land in one snapshot', () {
    resolver.resolve([xboxConnection('bt', ConnectionType.bluetooth)]);
    resolver.resolve([]);
    now = now.add(const Duration(seconds: 1));

    expect(resolver.resolve([xboxConnection('usb', ConnectionType.usb)]), {
      'usb': 'bt',
    });
  });

  test('does not link connections too far apart in time', () {
    resolver.resolve([xboxConnection('bt', ConnectionType.bluetooth)]);
    resolver.resolve([]);
    now = now.add(const Duration(minutes: 1));

    expect(resolver.resolve([xboxConnection('usb', ConnectionType.usb)]), {
      'usb': 'usb',
    });
  });

  test('does not link two connections of the same transport', () {
    resolver.resolve([xboxConnection('bt-1', ConnectionType.bluetooth)]);

    expect(
      resolver.resolve([xboxConnection('bt-2', ConnectionType.bluetooth)]),
      {'bt-2': 'bt-2'},
    );
  });

  test('remembers a learned link for later switches', () {
    resolver.resolve([xboxConnection('bt', ConnectionType.bluetooth)]);
    resolver.resolve([xboxConnection('usb', ConnectionType.usb)]);
    resolver.resolve([]);
    now = now.add(const Duration(hours: 1));

    expect(resolver.resolve([xboxConnection('usb', ConnectionType.usb)]), {
      'usb': 'bt',
    });
  });
}
