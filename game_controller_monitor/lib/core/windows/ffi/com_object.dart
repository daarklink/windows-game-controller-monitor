import 'dart:ffi';

import 'package:ffi/ffi.dart';

import 'guid.dart';
import 'hresult.dart';
import 'hstring.dart';

/// A COM interface pointer with typed access to its vtable slots.
///
/// WinRT getters all share the shape `HRESULT get_X(this, T* out)`, so a few
/// helpers keyed by vtable slot cover every call this app needs. Slot numbers
/// come from the interface declarations of the Windows SDK headers.
class ComObject {
  ComObject(this.pointer);

  final Pointer<Void> pointer;

  static const int _queryInterfaceSlot = 0;
  static const int _releaseSlot = 2;

  Pointer<Void> _slot(int index) =>
      pointer.cast<Pointer<Pointer<Void>>>().value[index];

  /// Returns null when the object does not implement [iid].
  ComObject? queryInterface(String iid) {
    final queryInterface = _slot(_queryInterfaceSlot)
        .cast<
          NativeFunction<
            Int32 Function(Pointer<Void>, Pointer<Guid>, Pointer<Pointer<Void>>)
          >
        >()
        .asFunction<
          int Function(Pointer<Void>, Pointer<Guid>, Pointer<Pointer<Void>>)
        >();
    return using((arena) {
      final result = arena<Pointer<Void>>();
      final hresult = queryInterface(pointer, arena.guid(iid), result);
      return succeeded(hresult) ? ComObject(result.value) : null;
    });
  }

  void release() {
    _slot(_releaseSlot)
        .cast<NativeFunction<Uint32 Function(Pointer<Void>)>>()
        .asFunction<int Function(Pointer<Void>)>()(pointer);
  }

  int getInt32(int slot) => using((arena) {
    final out = arena<Int32>();
    final getter = _slot(slot)
        .cast<NativeFunction<Int32 Function(Pointer<Void>, Pointer<Int32>)>>()
        .asFunction<int Function(Pointer<Void>, Pointer<Int32>)>();
    checkHResult(getter(pointer, out), 'getInt32(slot $slot)');
    return out.value;
  });

  int getUint32(int slot) => using((arena) {
    final out = arena<Uint32>();
    final getter = _slot(slot)
        .cast<NativeFunction<Int32 Function(Pointer<Void>, Pointer<Uint32>)>>()
        .asFunction<int Function(Pointer<Void>, Pointer<Uint32>)>();
    checkHResult(getter(pointer, out), 'getUint32(slot $slot)');
    return out.value;
  });

  int getUint16(int slot) => using((arena) {
    final out = arena<Uint16>();
    final getter = _slot(slot)
        .cast<NativeFunction<Int32 Function(Pointer<Void>, Pointer<Uint16>)>>()
        .asFunction<int Function(Pointer<Void>, Pointer<Uint16>)>();
    checkHResult(getter(pointer, out), 'getUint16(slot $slot)');
    return out.value;
  });

  /// WinRT `boolean` is a single byte in the ABI.
  bool getBoolean(int slot) => using((arena) {
    final out = arena<Uint8>();
    final getter = _slot(slot)
        .cast<NativeFunction<Int32 Function(Pointer<Void>, Pointer<Uint8>)>>()
        .asFunction<int Function(Pointer<Void>, Pointer<Uint8>)>();
    checkHResult(getter(pointer, out), 'getBoolean(slot $slot)');
    return out.value != 0;
  });

  String getString(int slot) => using((arena) {
    final out = arena<IntPtr>();
    final getter = _slot(slot)
        .cast<NativeFunction<Int32 Function(Pointer<Void>, Pointer<IntPtr>)>>()
        .asFunction<int Function(Pointer<Void>, Pointer<IntPtr>)>();
    checkHResult(getter(pointer, out), 'getString(slot $slot)');
    return HString.consume(out.value);
  });

  /// Returns null when the getter succeeds with a null object, which WinRT
  /// uses for optional values (`IReference<T>`, `TryGet...` methods).
  ComObject? getObject(int slot) => using((arena) {
    final out = arena<Pointer<Void>>();
    final getter = _slot(slot)
        .cast<
          NativeFunction<Int32 Function(Pointer<Void>, Pointer<Pointer<Void>>)>
        >()
        .asFunction<int Function(Pointer<Void>, Pointer<Pointer<Void>>)>();
    checkHResult(getter(pointer, out), 'getObject(slot $slot)');
    return out.value == nullptr ? null : ComObject(out.value);
  });

  /// Calls an indexed getter such as `IVectorView<T>::GetAt`.
  ComObject getObjectAt(int slot, int index) => using((arena) {
    final out = arena<Pointer<Void>>();
    final getter = _slot(slot)
        .cast<
          NativeFunction<
            Int32 Function(Pointer<Void>, Uint32, Pointer<Pointer<Void>>)
          >
        >()
        .asFunction<int Function(Pointer<Void>, int, Pointer<Pointer<Void>>)>();
    checkHResult(getter(pointer, index, out), 'getObjectAt(slot $slot)');
    return ComObject(out.value);
  });
}

/// Releases together every COM object adopted during a unit of work, the way
/// an arena frees native memory.
class ComScope {
  final _owned = <ComObject>[];

  T adopt<T extends ComObject?>(T object) {
    if (object != null) _owned.add(object);
    return object;
  }

  static T run<T>(T Function(ComScope scope) work) {
    final scope = ComScope();
    try {
      return work(scope);
    } finally {
      scope._releaseAll();
    }
  }

  void _releaseAll() {
    for (final object in _owned.reversed) {
      object.release();
    }
    _owned.clear();
  }
}
