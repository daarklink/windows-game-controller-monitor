import 'package:flutter_test/flutter_test.dart';
import 'package:game_controller_monitor/core/models/battery_info.dart';
import 'package:game_controller_monitor/core/models/connection_type.dart';
import 'package:game_controller_monitor/core/models/game_controller.dart';
import 'package:game_controller_monitor/core/observer/controller_observer.dart';
import 'package:game_controller_monitor/core/state/controller_registry.dart';

import 'test_fixtures.dart';

class RecordingObserver implements ControllerObserver {
  final events = <String>[];

  @override
  void onControllerConnected(GameController c) => events.add('+${c.id}');

  @override
  void onControllerUpdated(GameController c) => events.add('~${c.id}');

  @override
  void onControllerDisconnected(GameController c) => events.add('-${c.id}');
}

GameController controller(String id, int percent) => GameController(
  id: id,
  model: xboxSeries,
  connectionType: ConnectionType.bluetooth,
  battery: BatteryLevel(percent: percent, chargeState: ChargeState.discharging),
);

void main() {
  late ControllerRegistry registry;
  late RecordingObserver observer;

  setUp(() {
    registry = ControllerRegistry();
    observer = RecordingObserver();
    registry.addObserver(observer);
  });

  test('publishes connections and disconnections', () {
    registry.apply([controller('a', 50)]);
    registry.apply([]);

    expect(observer.events, ['+a', '-a']);
  });

  test('stays quiet when nothing changed', () {
    registry.apply([controller('a', 50)]);
    registry.apply([controller('a', 50)]);

    expect(observer.events, ['+a']);
  });

  test('publishes an update when the battery level changes', () {
    registry.apply([controller('a', 50)]);
    registry.apply([controller('a', 49)]);

    expect(observer.events, ['+a', '~a']);
  });

  test('replays connected controllers to a late observer', () {
    registry.apply([controller('a', 50)]);
    final lateObserver = RecordingObserver();

    registry.addObserver(lateObserver);

    expect(lateObserver.events, ['+a']);
  });
}
