import 'dart:ffi';

import 'package:ffi/ffi.dart';

import '../ffi/devquery_bindings.dart';
import '../ffi/hresult.dart';
import 'device_object.dart';
import 'device_property_key.dart';
import 'device_query_filter.dart';
import 'native_query_arguments.dart';

/// One-shot device query (`DevGetObjects`), to read properties right now.
abstract final class DeviceObjects {
  /// [objectType] is one of the [DevObjectType] constants.
  static List<DeviceObject> get({
    required int objectType,
    required List<DeviceQueryFilter> filters,
    required List<DevicePropertyKey> properties,
  }) {
    return using((arena) {
      final arguments = NativeQueryArguments.write(
        properties: properties,
        filters: filters,
        memory: arena,
      );
      final count = arena<Uint32>();
      final objects = arena<Pointer<DevObject>>();
      checkHResult(
        DevQueryApi.devGetObjects(
          objectType,
          DevQueryFlags.none,
          arguments.propertyCount,
          arguments.properties,
          arguments.filterCount,
          arguments.filters,
          count,
          objects,
        ),
        'DevGetObjects',
      );

      try {
        return [
          for (var index = 0; index < count.value; index++)
            DeviceObject.fromNative(objects.value[index], properties),
        ];
      } finally {
        DevQueryApi.devFreeObjects(count.value, objects.value);
      }
    });
  }
}
