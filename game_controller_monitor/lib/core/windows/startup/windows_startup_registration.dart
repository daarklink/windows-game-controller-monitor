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
  void repair() {
    final registered = _registeredCommand();
    if (registered == null || !File(executableIn(registered)).existsSync()) {
      enable();
    }
  }

  /// The executable of a `Run` command: quoted, or up to the first space.
  static String executableIn(String command) {
    final trimmed = command.trim();
    if (trimmed.startsWith('"')) {
      final end = trimmed.indexOf('"', 1);
      return end < 0 ? trimmed.substring(1) : trimmed.substring(1, end);
    }
    final space = trimmed.indexOf(' ');
    return space < 0 ? trimmed : trimmed.substring(0, space);
  }

  String? _registeredCommand() => using((arena) {
    final subKey = _runKey.toNativeUtf16(allocator: arena);
    final name = valueName.toNativeUtf16(allocator: arena);
    final size = arena<Uint32>();
    var status = Advapi32.regGetValue(
      Advapi32.hkeyCurrentUser,
      subKey,
      name,
      Advapi32.rrfRtRegSz,
      nullptr,
      nullptr,
      size,
    );
    if (status == Advapi32.errorFileNotFound) return null;
    _check(status, 'RegGetValueW');
    final data = arena<Uint8>(size.value).cast<Utf16>();
    status = Advapi32.regGetValue(
      Advapi32.hkeyCurrentUser,
      subKey,
      name,
      Advapi32.rrfRtRegSz,
      nullptr,
      data.cast(),
      size,
    );
    _check(status, 'RegGetValueW');
    return data.toDartString();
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
