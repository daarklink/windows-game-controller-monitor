import 'package:flutter/material.dart';

import '../presentation/controllers_view_model.dart';
import 'controller_grid.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key, required this.viewModel});

  final ControllersViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manettes connectées')),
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
