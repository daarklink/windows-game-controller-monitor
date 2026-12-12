/// Immutable snapshot of the user preferences; the defaults are those of a
/// first launch.
final class PreferenceValues {
  const PreferenceValues({
    this.estimateXboxUsbBattery = true,
    this.launchAtStartup = false,
    this.trayIconEnabled = true,
  });

  /// Over USB, show the last Bluetooth measurement of an Xbox pad rather
  /// than the four coarse levels the pad reports.
  final bool estimateXboxUsbBattery;

  /// Start with the Windows session, in the background.
  final bool launchAtStartup;

  /// One icon per controller in the notification area; closing the window
  /// then hides it there instead of quitting.
  final bool trayIconEnabled;

  PreferenceValues copyWith({
    bool? estimateXboxUsbBattery,
    bool? launchAtStartup,
    bool? trayIconEnabled,
  }) => PreferenceValues(
    estimateXboxUsbBattery:
        estimateXboxUsbBattery ?? this.estimateXboxUsbBattery,
    launchAtStartup: launchAtStartup ?? this.launchAtStartup,
    trayIconEnabled: trayIconEnabled ?? this.trayIconEnabled,
  );

  @override
  bool operator ==(Object other) =>
      other is PreferenceValues &&
      other.estimateXboxUsbBattery == estimateXboxUsbBattery &&
      other.launchAtStartup == launchAtStartup &&
      other.trayIconEnabled == trayIconEnabled;

  @override
  int get hashCode =>
      Object.hash(estimateXboxUsbBattery, launchAtStartup, trayIconEnabled);
}
