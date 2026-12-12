import '../models/controller_connection.dart';
import '../platform/controller_platform.dart';
import 'ffi/com_object.dart';
import 'raw_game_controller_mapper.dart';
import 'winrt/raw_game_controller.dart';
import 'winrt/winrt_interfaces.dart';
import 'winrt/winrt_runtime.dart';

/// Lists controllers through Windows.Gaming.Input, the WinRT successor of
/// XInput, which covers Xbox pads on every transport and HID game controllers.
class WgiControllerSource implements ControllerConnectionSource {
  WgiControllerSource({this.mapper = const RawGameControllerMapper()});

  final RawGameControllerMapper mapper;

  ComObject? _statics;

  /// The first call also starts Windows.Gaming.Input, which then discovers
  /// the controllers in the background: it usually returns an empty list.
  @override
  List<ControllerConnection> readConnections() {
    return ComScope.run((scope) {
      final controllers = scope.adopt(
        _rawGameControllerStatics.getObject(
          IRawGameControllerStatics.rawGameControllers,
        ),
      )!;
      final count = controllers.getUint32(IVectorView.size);

      return [
        for (var index = 0; index < count; index++)
          mapper.map(
            RawGameController(
              scope.adopt(controllers.getObjectAt(IVectorView.getAt, index)),
              scope,
            ),
            fallbackId: 'wgi-$index',
          ),
      ];
    });
  }

  ComObject get _rawGameControllerStatics => _statics ??= () {
    WinRtRuntime.ensureInitialized();
    return WinRtRuntime.activationFactory(
      IRawGameControllerStatics.runtimeClass,
      IRawGameControllerStatics.iid,
    );
  }();

  void dispose() {
    _statics?.release();
    _statics = null;
  }
}
