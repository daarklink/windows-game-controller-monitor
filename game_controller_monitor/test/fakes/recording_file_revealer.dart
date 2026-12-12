import 'package:game_controller_monitor/core/platform/file_revealer.dart';

class RecordingFileRevealer implements FileRevealer {
  final revealed = <String>[];

  @override
  Future<void> reveal(String path) async => revealed.add(path);
}
