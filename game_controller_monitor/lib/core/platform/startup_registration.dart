/// Launches the application when the user signs in to the session.
abstract interface class StartupRegistration {
  /// Registers the running executable, started in the background.
  void enable();

  void disable();

  /// At start-up: keeps the registration of another copy of the app, such
  /// as the installed one when a development build runs, unless it is
  /// missing or points to an executable that no longer exists.
  void repair();
}
