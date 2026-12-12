import 'dart:ffi';

import 'devprop_types.dart';

export 'devprop_types.dart';

/// Native relay built from `windows/devquery_forwarder`: DevQuery rejects
/// callbacks that live outside a loaded module, as Dart trampolines do. It
/// calls the function passed as query context with the same arguments.
abstract final class DevQueryForwarder {
  static final _library = DynamicLibrary.open('devquery_forwarder.dll');

  static final callback = _library
      .lookup<NativeFunction<DevQueryResultCallback>>('ForwardDevQueryResult');
}

abstract final class DevQueryApi {
  static final _library = DynamicLibrary.open('cfgmgr32.dll');

  static final devCreateObjectQuery = _library
      .lookupFunction<
        Int32 Function(
          Int32 objectType,
          Uint32 queryFlags,
          Uint32 requestedPropertyCount,
          Pointer<DevPropCompKey> requestedProperties,
          Uint32 filterExpressionCount,
          Pointer<DevPropFilterExpression> filter,
          Pointer<NativeFunction<DevQueryResultCallback>> callback,
          Pointer<Void> context,
          Pointer<Pointer<Void>> query,
        ),
        int Function(
          int,
          int,
          int,
          Pointer<DevPropCompKey>,
          int,
          Pointer<DevPropFilterExpression>,
          Pointer<NativeFunction<DevQueryResultCallback>>,
          Pointer<Void>,
          Pointer<Pointer<Void>>,
        )
      >('DevCreateObjectQuery');

  static final devCloseObjectQuery = _library
      .lookupFunction<
        Void Function(Pointer<Void>),
        void Function(Pointer<Void>)
      >('DevCloseObjectQuery');

  static final devGetObjects = _library
      .lookupFunction<
        Int32 Function(
          Int32 objectType,
          Uint32 queryFlags,
          Uint32 requestedPropertyCount,
          Pointer<DevPropCompKey> requestedProperties,
          Uint32 filterExpressionCount,
          Pointer<DevPropFilterExpression> filter,
          Pointer<Uint32> objectCount,
          Pointer<Pointer<DevObject>> objects,
        ),
        int Function(
          int,
          int,
          int,
          Pointer<DevPropCompKey>,
          int,
          Pointer<DevPropFilterExpression>,
          Pointer<Uint32>,
          Pointer<Pointer<DevObject>>,
        )
      >('DevGetObjects');

  static final devFreeObjects = _library
      .lookupFunction<
        Void Function(Uint32, Pointer<DevObject>),
        void Function(int, Pointer<DevObject>)
      >('DevFreeObjects');
}
