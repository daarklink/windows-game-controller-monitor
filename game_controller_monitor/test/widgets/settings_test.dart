import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_controller_monitor/core/preferences/preferences.dart';
import 'package:game_controller_monitor/presentation/controllers_view_model.dart';
import 'package:game_controller_monitor/presentation/settings_view_model.dart';
import 'package:game_controller_monitor/widgets/dashboard_page.dart';

import '../fakes/in_memory_preferences_store.dart';

void main() {
  late InMemoryPreferencesStore store;
  late SettingsViewModel settings;

  setUp(() async {
    store = InMemoryPreferencesStore();
    settings = SettingsViewModel(
      await Preferences.load(store),
      preferencesFilePath: 'preferences.json',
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
      find.text('Afficher une icône dans la zone de notification'),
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
}
