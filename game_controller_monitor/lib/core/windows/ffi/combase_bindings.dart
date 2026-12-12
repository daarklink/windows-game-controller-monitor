import 'dart:ffi';

import 'package:ffi/ffi.dart';

import 'guid.dart';

/// Minimal bindings to `combase.dll`, the WinRT runtime entry points.
abstract final class Combase {
  static final _library = DynamicLibrary.open('combase.dll');

  static const int roInitMultithreaded = 1;

  static final roInitialize = _library
      .lookupFunction<Int32 Function(Int32), int Function(int)>('RoInitialize');

  static final roGetActivationFactory = _library
      .lookupFunction<
        Int32 Function(IntPtr, Pointer<Guid>, Pointer<Pointer<Void>>),
        int Function(int, Pointer<Guid>, Pointer<Pointer<Void>>)
      >('RoGetActivationFactory');

  static final windowsCreateString = _library
      .lookupFunction<
        Int32 Function(Pointer<Utf16>, Uint32, Pointer<IntPtr>),
        int Function(Pointer<Utf16>, int, Pointer<IntPtr>)
      >('WindowsCreateString');

  static final windowsDeleteString = _library
      .lookupFunction<Int32 Function(IntPtr), int Function(int)>(
        'WindowsDeleteString',
      );

  static final windowsGetStringRawBuffer = _library
      .lookupFunction<
        Pointer<Utf16> Function(IntPtr, Pointer<Uint32>),
        Pointer<Utf16> Function(int, Pointer<Uint32>)
      >('WindowsGetStringRawBuffer');
}
