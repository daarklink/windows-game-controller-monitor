import 'package:flutter/material.dart';

import '../core/models/game_controller.dart';
import 'controller_card.dart';

class ControllerGrid extends StatelessWidget {
  const ControllerGrid({super.key, required this.controllers});

  final List<GameController> controllers;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(24),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 360,
        mainAxisExtent: 210,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
      ),
      itemCount: controllers.length,
      itemBuilder: (context, index) {
        final controller = controllers[index];
        return ControllerCard(
          key: ValueKey(controller.id),
          controller: controller,
        );
      },
    );
  }
}

class NoControllerPlaceholder extends StatelessWidget {
  const NoControllerPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.sports_esports_outlined, size: 72, color: color),
          const SizedBox(height: 16),
          Text('Aucune manette détectée', style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(
            'Branchez une manette en USB ou allumez une manette appairée en Bluetooth.',
            textAlign: TextAlign.center,
            style: TextStyle(color: color),
          ),
        ],
      ),
    );
  }
}
