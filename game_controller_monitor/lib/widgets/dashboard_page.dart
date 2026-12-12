import 'package:flutter/material.dart';

import '../presentation/controllers_view_model.dart';
import '../presentation/settings_view_model.dart';
import 'controller_grid.dart';
import 'settings_page.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({
    super.key,
    required this.viewModel,
    required this.settings,
  });

  final ControllersViewModel viewModel;
  final SettingsViewModel settings;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manettes connectées'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Paramètres',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => SettingsPage(viewModel: settings),
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) {
          final controllers = viewModel.controllers;
          return controllers.isEmpty
              ? const NoControllerPlaceholder()
              : ControllerGrid(controllers: controllers);
        },
      ),
    );
  }
}
