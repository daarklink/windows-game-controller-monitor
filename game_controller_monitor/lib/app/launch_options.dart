/// Command-line options of the executable.
final class LaunchOptions {
  const LaunchOptions({this.startInBackground = false});

  factory LaunchOptions.parse(List<String> arguments) =>
      LaunchOptions(startInBackground: arguments.contains(backgroundFlag));

  /// Added by the start-up entry. The runner then leaves the window hidden
  /// (see `windows/runner/main.cpp`) and Dart decides where it goes.
  static const backgroundFlag = '--background';

  final bool startInBackground;
}
