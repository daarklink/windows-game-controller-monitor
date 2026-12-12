import 'dart:ffi';

import 'package:ffi/ffi.dart';

import '../ffi/devquery_bindings.dart';
import '../ffi/hresult.dart';
import 'device_property_key.dart';
import 'device_query_filter.dart';
import 'native_query_arguments.dart';

/// A live Windows device query (`DevCreateObjectQuery`), the native engine
/// behind `DeviceWatcher`: Windows calls back whenever an object starts or
/// stops matching [filters], or when one of its [watchedProperties] changes.
///
/// The callback runs on a thread-pool thread and reaches Dart through
/// [DevQueryForwarder]. It is only used as a wake-up signal: its payload is
/// freed as soon as it returns, before Dart runs, so it is never read.
class DeviceQuery {
  DeviceQuery({
    required this.objectType,
    required this.filters,
    this.watchedProperties = const [],
  });

  /// One of the [DevObjectType] constants.
  final int objectType;
  final List<DeviceQueryFilter> filters;
  final List<DevicePropertyKey> watchedProperties;

  Arena? _memory;
  NativeCallable<DevQueryResultCallback>? _callback;
  Pointer<Void> _handle = nullptr;

  bool get isOpen => _handle != nullptr;

  void open(void Function() onChanged) {
    if (isOpen) return;
    final memory = _memory = Arena();
    final callback = _callback =
        NativeCallable<DevQueryResultCallback>.listener(
          (Pointer<Void> query, Pointer<Void> context, Pointer<Void> action) =>
              onChanged(),
        );

    final arguments = NativeQueryArguments.write(
      properties: watchedProperties,
      filters: filters,
      memory: memory,
    );
    final handle = memory<Pointer<Void>>();
    final hresult = DevQueryApi.devCreateObjectQuery(
      objectType,
      DevQueryFlags.updateResults,
      arguments.propertyCount,
      arguments.properties,
      arguments.filterCount,
      arguments.filters,
      DevQueryForwarder.callback,
      callback.nativeFunction.cast(),
      handle,
    );
    if (!succeeded(hresult)) {
      _release();
      throw WindowsApiException('DevCreateObjectQuery', hresult);
    }
    _handle = handle.value;
  }

  /// Blocks until callbacks in flight have returned.
  void close() {
    if (isOpen) DevQueryApi.devCloseObjectQuery(_handle);
    _release();
  }

  void _release() {
    _handle = nullptr;
    _callback?.close();
    _callback = null;
    _memory?.releaseAll();
    _memory = null;
  }
}
