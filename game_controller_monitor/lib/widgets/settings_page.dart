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
                        "Lance l'application en arrière-plan à l'ouverture "
                        "de la session : dans la zone de notification si "
                        "l'icône est activée, sinon réduite dans la barre des "
                        'tâches.',
                    value: values.launchAtStartup,
                    onChanged: viewModel.setLaunchAtStartup,
                  ),
                ],
              ),
              SettingsSection(
                title: 'Zone de notification',
                children: [
                  PreferenceCheckbox(
                    title: 'Afficher les manettes dans la zone de notification',
                    description:
                        'Une icône par manette, avec son niveau de batterie. '
                        "Fermer la fenêtre la range alors dans cette zone ; "
                        "« Quitter » dans le menu de l'icône ferme "
                        "l'application.",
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
