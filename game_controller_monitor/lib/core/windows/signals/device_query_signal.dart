import '../../platform/controller_platform.dart';
import '../devquery/device_query.dart';

class DeviceQuerySignal implements ChangeSignal {
  DeviceQuerySignal(this._query);

  final DeviceQuery _query;

  @override
  void start(void Function() onChanged) => _query.open(onChanged);

  @override
  void stop() => _query.close();
}
