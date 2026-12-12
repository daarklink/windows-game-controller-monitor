import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';

import '../../platform/startup_registration.dart';
import '../ffi/advapi32_bindings.dart';
import '../ffi/hresult.dart';

/// Registers the app in `HKCU\Software\Microsoft\Windows\CurrentVersion\Run`,
/// the per-user start-up list that Task Manager also shows. It needs no
/// administrator rights, even when the app is installed under Program Files.
class WindowsStartupRegistration implements StartupRegistration {
  WindowsStartupRegistration({required this.arguments, String? executable})
    : executable = executable ?? Platform.resolvedExecutable;

  static const _runKey = r'Software\Microsoft\Windows\CurrentVersion\Run';
  static const valueName = 'GameControllerMonitor';

  final String executable;
  final List<String> arguments;

  String get command => ['"$executable"', ...arguments].join(' ');

  @override
  void enable() => using((arena) {
    final data = command.toNativeUtf16(allocator: arena);
    final status = Advapi32.regSetKeyValue(
      Advapi32.hkeyCurrentUser,
      _runKey.toNativeUtf16(allocator: arena),
      valueName.toNativeUtf16(allocator: arena),
      Advapi32.regSz,
      data.cast(),
      (command.length + 1) * sizeOf<Uint16>(),
    );
    _check(status, 'RegSetKeyValueW');
  });

  @override
  void disable() => using((arena) {
    final status = Advapi32.regDeleteKeyValue(
      Advapi32.hkeyCurrentUser,
      _runKey.toNativeUtf16(allocator: arena),
      valueName.toNativeUtf16(allocator: arena),
    );
    if (status != Advapi32.errorFileNotFound) {
      _check(status, 'RegDeleteKeyValueW');
    }
  });

  void _check(int status, String operation) {
    if (status != Advapi32.errorSuccess) {
      throw WindowsApiException(operation, hresultFromWin32(status));
    }
  }
}
