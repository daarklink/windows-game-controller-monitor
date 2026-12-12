import 'package:flutter/material.dart';

import '../core/models/game_controller.dart';
import 'battery_widgets.dart';
import 'brand_widgets.dart';
import 'connection_widgets.dart';

class ControllerCard extends StatelessWidget {
  const ControllerCard({super.key, required this.controller});

  final GameController controller;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ControllerBrandLogo(family: controller.model.family),
                const SizedBox(width: 14),
                Expanded(child: ControllerTitle(model: controller.model)),
                const SizedBox(width: 8),
                ConnectionBadge(type: controller.connectionType),
              ],
            ),
            const Spacer(),
            BatteryPanel(battery: controller.battery),
          ],
        ),
      ),
    );
  }
}
