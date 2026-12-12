import 'package:flutter/material.dart';

import '../presentation/settings_view_model.dart';
import 'settings_widgets.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.viewModel});

  final SettingsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Paramètres')),
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) {
          final values = viewModel.values;
          return ListView(
            children: [
              SettingsSection(
                title: 'Batterie',
                children: [
                  PreferenceCheckbox(
                    title: 'Estimer la batterie des manettes Xbox en USB',
                    description:
                        'Affiche la dernière mesure Bluetooth tant que la '
                        'manette est branchée sans se recharger. Décoché : '
                        'niveau approximatif transmis par la manette '
                        '(4 paliers).',
                    value: values.estimateXboxUsbBattery,
                    onChanged: viewModel.setEstimateXboxUsbBattery,
                  ),
                ],
              ),
              SettingsSection(
                title: 'Démarrage',
                children: [
                  PreferenceCheckbox(
                    title: 'Démarrer avec Windows',
                    description:
                        "Lance l'application réduite, en arrière-plan, à "
                        "l'ouverture de la session.",
                    value: values.launchAtStartup,
                    onChanged: viewModel.setLaunchAtStartup,
                  ),
                ],
              ),
              SettingsSection(
                title: 'Zone de notification',
                children: [
                  PreferenceCheckbox(
                    title: 'Afficher une icône dans la zone de notification',
                    description:
                        "Bientôt disponible : le réglage est déjà enregistré "
                        "et sera appliqué par l'icône.",
                    value: values.trayIconEnabled,
                    onChanged: viewModel.setTrayIconEnabled,
                  ),
                ],
              ),
              const Divider(height: 32),
              PreferencesFileLocation(
                path: viewModel.preferencesFilePath,
                onOpen: viewModel.revealPreferencesFile,
              ),
            ],
          );
        },
      ),
    );
  }
}
