import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_controller_monitor/core/preferences/preferences.dart';
import 'package:game_controller_monitor/presentation/controllers_view_model.dart';
import 'package:game_controller_monitor/presentation/settings_view_model.dart';
import 'package:game_controller_monitor/widgets/dashboard_page.dart';

import '../fakes/in_memory_preferences_store.dart';
import '../fakes/recording_file_revealer.dart';

void main() {
  late InMemoryPreferencesStore store;
  late RecordingFileRevealer revealer;
  late SettingsViewModel settings;

  setUp(() async {
    store = InMemoryPreferencesStore();
    revealer = RecordingFileRevealer();
    settings = SettingsViewModel(
      await Preferences.load(store),
      preferencesFilePath: 'preferences.json',
      fileRevealer: revealer,
    );
  });

  Future<void> openSettings(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: DashboardPage(
          viewModel: ControllersViewModel(),
          settings: settings,
        ),
      ),
    );
    await tester.tap(find.byTooltip('Paramètres'));
    await tester.pumpAndSettle();
  }

  testWidgets('the settings button opens the settings page', (tester) async {
    await openSettings(tester);

    expect(find.text('Démarrer avec Windows'), findsOneWidget);
    expect(
      find.text('Estimer la batterie des manettes Xbox en USB'),
      findsOneWidget,
    );
    expect(
      find.text('Afficher les manettes dans la zone de notification'),
      findsOneWidget,
    );
  });

  testWidgets('ticking a box saves the preference', (tester) async {
    await openSettings(tester);

    await tester.tap(find.text('Démarrer avec Windows'));
    await tester.pumpAndSettle();

    expect(store.saved.launchAtStartup, isTrue);
    final checkbox = tester.widget<CheckboxListTile>(
      find.widgetWithText(CheckboxListTile, 'Démarrer avec Windows'),
    );
    expect(checkbox.value, isTrue);
  });

  testWidgets('tapping the file path shows it in the file manager', (
    tester,
  ) async {
    // A desktop window: the whole settings page fits.
    tester.view.physicalSize = const Size(1280, 1024);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await openSettings(tester);

    await tester.tap(find.text('preferences.json'));
    await tester.pumpAndSettle();

    expect(revealer.revealed, ['preferences.json']);
  });
}
