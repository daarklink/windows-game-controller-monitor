import 'package:flutter/painting.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../core/models/controller_model.dart';

/// Visual identity of a controller family.
///
/// Font Awesome ships the Xbox and PlayStation logos; no free icon library
/// distributes the Nintendo logo, so Nintendo pads get a generic glyph.
final class ControllerBrand {
  const ControllerBrand._(this.label, this.logo, this.color);

  factory ControllerBrand.of(ControllerFamily family) => switch (family) {
    ControllerFamily.xbox => _xbox,
    ControllerFamily.playstation => _playstation,
    ControllerFamily.nintendo => _nintendo,
    ControllerFamily.generic => _generic,
  };

  static const _xbox = ControllerBrand._(
    'Xbox',
    FontAwesomeIcons.xbox,
    Color(0xFF107C10),
  );
  static const _playstation = ControllerBrand._(
    'PlayStation',
    FontAwesomeIcons.playstation,
    Color(0xFF0070D1),
  );
  static const _nintendo = ControllerBrand._(
    'Nintendo Switch',
    FontAwesomeIcons.gamepad,
    Color(0xFFE60012),
  );
  static const _generic = ControllerBrand._(
    'Autre manette',
    FontAwesomeIcons.gamepad,
    Color(0xFF607D8B),
  );

  final String label;
  final FaIconData logo;
  final Color color;
}
