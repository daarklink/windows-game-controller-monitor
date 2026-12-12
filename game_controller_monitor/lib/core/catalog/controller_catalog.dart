import '../models/controller_model.dart';
import 'known_products.dart';

/// Identifies controllers from the vendor and product ids every bus exposes.
final class ControllerCatalog {
  const ControllerCatalog();

  static const _genericName = 'Manette de jeu';

  /// [reportedName] is what the operating system calls the device; it is used
  /// for products missing from the catalog.
  ControllerModel identify({
    required int vendorId,
    required int productId,
    required String reportedName,
  }) {
    final family = vendorFamilies[vendorId] ?? ControllerFamily.generic;
    final knownName = knownProducts[vendorId]?[productId]?.name;
    final fallbackName = reportedName.trim().isEmpty
        ? _genericName
        : reportedName.trim();
    return ControllerModel(family: family, name: knownName ?? fallbackName);
  }

  bool isBluetoothVariant({required int vendorId, required int productId}) =>
      knownProducts[vendorId]?[productId]?.bluetoothVariant ?? false;
}
