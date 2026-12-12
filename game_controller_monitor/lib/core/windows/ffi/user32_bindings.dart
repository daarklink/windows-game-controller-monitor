import 'dart:ffi';

import 'package:ffi/ffi.dart';

abstract final class User32 {
  static final _library = DynamicLibrary.open('user32.dll');

  static const int swHide = 0;
  static const int swShowMinNoActive = 7;
  static const int swRestore = 9;

  static final findWindowEx = _library
      .lookupFunction<
        Pointer<Void> Function(
          Pointer<Void> parent,
          Pointer<Void> childAfter,
          Pointer<Utf16> className,
          Pointer<Utf16> windowName,
        ),
        Pointer<Void> Function(
          Pointer<Void>,
          Pointer<Void>,
          Pointer<Utf16>,
          Pointer<Utf16>,
        )
      >('FindWindowExW');

  static final getWindowThreadProcessId = _library
      .lookupFunction<
        Uint32 Function(Pointer<Void> window, Pointer<Uint32> processId),
        int Function(Pointer<Void>, Pointer<Uint32>)
      >('GetWindowThreadProcessId');

  static final showWindow = _library
      .lookupFunction<
        Int32 Function(Pointer<Void> window, Int32 command),
        int Function(Pointer<Void>, int)
      >('ShowWindow');
}
