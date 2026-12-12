import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../core/models/connection_type.dart';

/// Connection icon with a tooltip explaining how the controller is linked.
class ConnectionBadge extends StatelessWidget {
  const ConnectionBadge({super.key, required this.type});

  final ConnectionType type;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (icon, description) = switch (type) {
      ConnectionType.usb => (
        FontAwesomeIcons.plug,
        'Branchée en USB (filaire)',
      ),
      ConnectionType.bluetooth => (
        FontAwesomeIcons.bluetoothB,
        'Connectée en Bluetooth (sans fil)',
      ),
      ConnectionType.wirelessAdapter => (
        FontAwesomeIcons.wifi,
        'Sans fil, via l\'adaptateur Xbox Wireless',
      ),
    };

    return Tooltip(
      message: description,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(10),
        ),
        child: FaIcon(
          icon,
          size: 16,
          color: colors.onSurfaceVariant,
          semanticLabel: description,
        ),
      ),
    );
  }
}
