import 'dart:ffi';

import 'package:ffi/ffi.dart';

import '../ffi/com_object.dart';
import '../ffi/combase_bindings.dart';
import '../ffi/guid.dart';
import '../ffi/hresult.dart';
import '../ffi/hstring.dart';

abstract final class WinRtRuntime {
  /// The Flutter runner already initialises COM as single-threaded on the
  /// platform thread, which is fine: the objects used here are agile.
  static void ensureInitialized() {
    final hresult = Combase.roInitialize(Combase.roInitMultithreaded);
    if (hresult != rpcEChangedMode) checkHResult(hresult, 'RoInitialize');
  }

  static ComObject activationFactory(String runtimeClass, String iid) {
    return HString.use(runtimeClass, (className) {
      return using((arena) {
        final factory = arena<Pointer<Void>>();
        checkHResult(
          Combase.roGetActivationFactory(className, arena.guid(iid), factory),
          'RoGetActivationFactory($runtimeClass)',
        );
        return ComObject(factory.value);
      });
    });
  }
}
