/// Launches the application when the user signs in to the session.
abstract interface class StartupRegistration {
  /// Registers the running executable, started in the background.
  void enable();

  void disable();
}
