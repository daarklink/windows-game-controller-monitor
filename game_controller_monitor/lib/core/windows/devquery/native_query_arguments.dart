import 'dart:ffi';

import '../ffi/devprop_types.dart';
import 'device_property_key.dart';
import 'device_query_filter.dart';

/// Requested properties and filters written into native memory, as both
/// `DevCreateObjectQuery` and `DevGetObjects` expect them.
final class NativeQueryArguments {
  /// [memory] must zero-initialise, as `calloc` and `Arena` do.
  NativeQueryArguments.write({
    required List<DevicePropertyKey> properties,
    required List<DeviceQueryFilter> filters,
    required Allocator memory,
  }) : propertyCount = properties.length,
       filterCount = filters.length,
       properties = _writeProperties(properties, memory),
       filters = _writeFilters(filters, memory);

  final int propertyCount;
  final Pointer<DevPropCompKey> properties;
  final int filterCount;
  final Pointer<DevPropFilterExpression> filters;

  static Pointer<DevPropCompKey> _writeProperties(
    List<DevicePropertyKey> properties,
    Allocator memory,
  ) {
    if (properties.isEmpty) return nullptr;
    final keys = memory<DevPropCompKey>(properties.length);
    for (final (index, key) in properties.indexed) {
      key.writeTo(keys[index].key);
    }
    return keys;
  }

  static Pointer<DevPropFilterExpression> _writeFilters(
    List<DeviceQueryFilter> filters,
    Allocator memory,
  ) {
    if (filters.isEmpty) return nullptr;
    final expressions = memory<DevPropFilterExpression>(filters.length);
    for (final (index, filter) in filters.indexed) {
      filter.writeTo(expressions[index], memory);
    }
    return expressions;
  }
}
