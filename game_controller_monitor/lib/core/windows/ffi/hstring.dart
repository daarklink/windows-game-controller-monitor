import 'dart:ffi';

import 'package:ffi/ffi.dart';

import 'combase_bindings.dart';
import 'hresult.dart';

/// Helpers converting between Dart strings and WinRT `HSTRING` handles.
abstract final class HString {
  /// Creates a temporary `HSTRING` for [value], valid only inside [use].
  static T use<T>(String value, T Function(int handle) body) {
    return using((arena) {
      final handle = arena<IntPtr>();
      checkHResult(
        Combase.windowsCreateString(
          value.toNativeUtf16(allocator: arena),
          value.length,
          handle,
        ),
        'WindowsCreateString',
      );
      try {
        return body(handle.value);
      } finally {
        Combase.windowsDeleteString(handle.value);
      }
    });
  }

  /// Reads an `HSTRING` returned by WinRT and frees it, as the caller owns it.
  static String consume(int handle) {
    if (handle == 0) return '';
    try {
      return using((arena) {
        final length = arena<Uint32>();
        final buffer = Combase.windowsGetStringRawBuffer(handle, length);
        return buffer.toDartString(length: length.value);
      });
    } finally {
      Combase.windowsDeleteString(handle);
    }
  }
}
