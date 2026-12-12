import 'dart:ffi';

import '../ffi/devquery_bindings.dart';
import '../ffi/guid.dart';
import 'device_property_key.dart';

/// One term of a device query filter.
final class DeviceQueryFilter {
  const DeviceQueryFilter._(this._operator, {this.key, this.guid, this.isTrue});

  const DeviceQueryFilter.exists(DevicePropertyKey key)
    : this._(DevPropOperator.exists, key: key);

  const DeviceQueryFilter.isTrue(DevicePropertyKey key)
    : this._(DevPropOperator.equals, key: key, isTrue: true);

  const DeviceQueryFilter.equalsGuid(DevicePropertyKey key, String guid)
    : this._(DevPropOperator.equals, key: key, guid: guid);

  static List<DeviceQueryFilter> anyOf(Iterable<DeviceQueryFilter> terms) => [
    const DeviceQueryFilter._(DevPropOperator.orOpen),
    ...terms,
    const DeviceQueryFilter._(DevPropOperator.orClose),
  ];

  /// Windows rejects an implicit AND next to an [anyOf] group: wrap the whole
  /// filter in [allOf] in that case.
  static List<DeviceQueryFilter> allOf(Iterable<DeviceQueryFilter> terms) => [
    const DeviceQueryFilter._(DevPropOperator.andOpen),
    ...terms,
    const DeviceQueryFilter._(DevPropOperator.andClose),
  ];

  final int _operator;
  final DevicePropertyKey? key;
  final String? guid;
  final bool? isTrue;

  /// [target] must be zero-initialised; values are allocated with [allocator].
  void writeTo(DevPropFilterExpression target, Allocator allocator) {
    target.filterOperator = _operator;
    final property = target.property;
    key?.writeTo(property.compKey.key);

    if (guid case final guid?) {
      property
        ..type = DevPropType.guid
        ..bufferSize = sizeOf<Guid>()
        ..buffer = allocator.guid(guid).cast();
    } else if (isTrue != null) {
      property
        ..type = DevPropType.boolean
        ..bufferSize = sizeOf<Uint8>()
        ..buffer = (allocator<Uint8>()..value = devPropTrue).cast();
    } else {
      property.type = DevPropType.empty;
    }
  }
}
