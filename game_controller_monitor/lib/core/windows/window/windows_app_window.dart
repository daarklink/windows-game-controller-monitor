import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';

import '../../platform/app_window.dart';
import '../ffi/user32_bindings.dart';

/// The Flutter runner window of this process, driven through user32.
class WindowsAppWindow implements AppWindow {
  /// Declared in `windows/runner/win32_window.cpp`.
  static const _runnerWindowClass = 'FLUTTER_RUNNER_WIN32_WINDOW';

  Pointer<Void>? _handle;

  @override
  void minimize() => User32.showWindow(_window, User32.swShowMinNoActive);

  @override
  void hide() => User32.showWindow(_window, User32.swHide);

  @override
  void restore() => User32.showWindow(_window, User32.swRestore);

  Pointer<Void> get _window => _handle ??= _findRunnerWindow();

  /// Other instances of the app own windows of the same class: keep the one
  /// belonging to this process.
  Pointer<Void> _findRunnerWindow() => using((arena) {
    final className = _runnerWindowClass.toNativeUtf16(allocator: arena);
    final owner = arena<Uint32>();
    var window = nullptr.cast<Void>();
    do {
      window = User32.findWindowEx(nullptr, window, className, nullptr);
      if (window == nullptr) throw StateError('Runner window not found');
      User32.getWindowThreadProcessId(window, owner);
    } while (owner.value != pid);
    return window;
  });
}
