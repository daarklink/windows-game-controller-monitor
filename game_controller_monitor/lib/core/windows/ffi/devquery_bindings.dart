import 'dart:ffi';

import 'package:ffi/ffi.dart';

import 'guid.dart';

// Structures and functions of `devquery.h`, `devpropdef.h` and
// `devfiltertypes.h`. Dart lays the structs out with the C alignment rules.

final class DevPropKey extends Struct {
  external Guid formatId;

  @Uint32()
  external int propertyId;
}

final class DevPropCompKey extends Struct {
  external DevPropKey key;

  @Int32()
  external int store;

  external Pointer<Utf16> localeName;
}

final class DevProperty extends Struct {
  external DevPropCompKey compKey;

  @Uint32()
  external int type;

  @Uint32()
  external int bufferSize;

  external Pointer<Void> buffer;
}

final class DevPropFilterExpression extends Struct {
  @Int32()
  external int filterOperator;

  external DevProperty property;
}

typedef DevQueryResultCallback = Void Function(
  Pointer<Void> query,
  Pointer<Void> context,
  Pointer<Void> actionData,
);

abstract final class DevObjectType {
  static const int deviceInterface = 1;
  static const int device = 3;
}

abstract final class DevQueryFlags {
  static const int updateResults = 0x1;
}

abstract final class DevPropType {
  static const int empty = 0x00;
  static const int guid = 0x0D;
  static const int boolean = 0x11;
}

abstract final class DevPropOperator {
  static const int exists = 0x00000001;
  static const int equals = 0x00000002;
  static const int andOpen = 0x00100000;
  static const int andClose = 0x00200000;
  static const int orOpen = 0x00300000;
  static const int orClose = 0x00400000;
}

/// `DEVPROP_TRUE`: device booleans are a byte set to -1.
const int devPropTrue = 0xFF;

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
}
