/// Shows a file in the system file manager.
abstract interface class FileRevealer {
  /// Opens the folder of [path] with the file selected; a file that does not
  /// exist yet only opens its folder, created if needed.
  Future<void> reveal(String path);
}
