import 'dart:io';

import '../../platform/file_revealer.dart';

/// Opens File Explorer through `explorer.exe /select,<path>`.
class WindowsFileRevealer implements FileRevealer {
  @override
  Future<void> reveal(String path) async {
    final file = File(path);
    final arguments = await file.exists()
        ? ['/select,', file.path]
        : [(await file.parent.create(recursive: true)).path];
    // Explorer returns 1 even on success: its exit code means nothing.
    await Process.start(
      'explorer.exe',
      arguments,
      mode: ProcessStartMode.detached,
    );
  }
}
