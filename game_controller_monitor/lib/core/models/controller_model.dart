enum ControllerFamily { xbox, playstation, nintendo, generic }

/// Hardware model of a controller, identified from its vendor and product ids.
final class ControllerModel {
  const ControllerModel({required this.family, required this.name});

  final ControllerFamily family;
  final String name;

  @override
  bool operator ==(Object other) =>
      other is ControllerModel && other.family == family && other.name == name;

  @override
  int get hashCode => Object.hash(family, name);

  @override
  String toString() => '${family.name}: $name';
}
