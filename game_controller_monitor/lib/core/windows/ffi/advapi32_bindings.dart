import 'dart:ffi';

import 'package:ffi/ffi.dart';

abstract final class Advapi32 {
  static final _library = DynamicLibrary.open('advapi32.dll');

  /// `HKEY_CURRENT_USER`: the 32-bit constant 0x80000001, sign-extended.
  static final hkeyCurrentUser = Pointer<Void>.fromAddress(-0x7FFFFFFF);

  static const int regSz = 1;
  static const int errorSuccess = 0;
  static const int errorFileNotFound = 2;

  static final regSetKeyValue = _library
      .lookupFunction<
        Int32 Function(
          Pointer<Void> key,
          Pointer<Utf16> subKey,
          Pointer<Utf16> valueName,
          Uint32 type,
          Pointer<Void> data,
          Uint32 dataSize,
        ),
        int Function(
          Pointer<Void>,
          Pointer<Utf16>,
          Pointer<Utf16>,
          int,
          Pointer<Void>,
          int,
        )
      >('RegSetKeyValueW');

  static final regDeleteKeyValue = _library
      .lookupFunction<
        Int32 Function(Pointer<Void>, Pointer<Utf16>, Pointer<Utf16>),
        int Function(Pointer<Void>, Pointer<Utf16>, Pointer<Utf16>)
      >('RegDeleteKeyValueW');
}
