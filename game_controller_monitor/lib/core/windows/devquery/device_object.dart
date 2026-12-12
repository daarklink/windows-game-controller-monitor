import 'dart:ffi';

import 'package:ffi/ffi.dart';

import '../ffi/devprop_types.dart';
import 'device_property_key.dart';

/// A device and the requested properties, copied out of native memory.
final class DeviceObject {
  DeviceObject(this.id, this._values);

  factory DeviceObject.fromNative(
    DevObject native,
    List<DevicePropertyKey> requested,
  ) {
    final values = <DevicePropertyKey, Object>{};
    for (var index = 0; index < native.propertyCount; index++) {
      final property = native.properties[index];
      final key = requested
          .where((key) => key.matches(property.compKey.key))
          .firstOrNull;
      final value = _decode(property);
      if (key != null && value != null) values[key] = value;
    }
    return DeviceObject(native.objectId.toDartString(), values);
  }

  final String id;
  final Map<DevicePropertyKey, Object> _values;

  int? byte(DevicePropertyKey key) => _values[key] as int?;

  bool? boolean(DevicePropertyKey key) => _values[key] as bool?;

  List<String> stringList(DevicePropertyKey key) =>
      _values[key] as List<String>? ?? const [];

  static Object? _decode(DevProperty property) {
    if (property.buffer == nullptr) return null;
    return switch (property.type) {
      DevPropType.byte => property.buffer.cast<Uint8>().value,
      DevPropType.boolean => property.buffer.cast<Uint8>().value != 0,
      DevPropType.stringList => _decodeMultiString(property),
      _ => null,
    };
  }

  /// A `REG_MULTI_SZ`: UTF-16 strings separated by a null character.
  static List<String> _decodeMultiString(DevProperty property) {
    final units = property.buffer.cast<Uint16>().asTypedList(
      property.bufferSize ~/ sizeOf<Uint16>(),
    );
    return String.fromCharCodes(units)
        .split('\u0000')
        .where((item) => item.isNotEmpty)
        .toList();
  }
}
