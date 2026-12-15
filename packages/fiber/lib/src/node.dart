// ignore_for_file: document_ignores

import 'dart:ffi';

import 'package:ffi/ffi.dart';
import 'package:fiber/src/env.dart';
import 'package:fiber/src/errors.dart';
import 'package:fiber/src/ffi_helpers.dart';
import 'package:fiber_native/fiber_native.dart';

class FiberStartConfig {
  const FiberStartConfig({
    required this.configPath,
    required this.databasePrefix,
    this.logLevel = 'info',
    this.keyPassword,
  });

  final String configPath;
  final String databasePrefix;
  final String logLevel;

  /// Sets FIBER_SECRET_KEY_PASSWORD for this process before starting.
  final String? keyPassword;
}

/// Synchronous core. Blocking calls: it is meant to run inside a worker
/// isolate (next step). For the first POC it runs on the UI isolate.
final class FiberNodeCore {
  // One node per process (FFI guide), so the guard is static.
  static bool _processHasNode = false;

  Pointer<FiberHandle>? _handle;

  bool get isRunning => _handle != null;
  String get nativeVersion =>
      fiberBindings.fiber_version().cast<Utf8>().toDartString();

  void start(FiberStartConfig c) {
    if (_processHasNode) {
      throw const FiberStateException(
        'a node is already running in this process',
      );
    }
    if (c.keyPassword != null) {
      setProcessEnv('FIBER_SECRET_KEY_PASSWORD', c.keyPassword!);
    }
    final handle = using((arena) {
      final options = arena<FiberStartOptions>();
      // malloc memory is not zeroed, so every field is set explicitly.
      options.ref
        ..config_path = c.configPath.toNativeUtf8(allocator: arena).cast<Char>()
        ..database_prefix = c.databasePrefix
            .toNativeUtf8(allocator: arena)
            .cast<Char>()
        ..log_level = c.logLevel.toNativeUtf8(allocator: arena).cast<Char>()
        ..event_callback = nullptr
        ..event_callback_user_data = nullptr;
      final out = arena<Pointer<FiberHandle>>();
      // ignore: cascade_invocations
      out.value = nullptr;
      // TODO(abdulrasheed): should be converted to cascading?
      checkStatus(fiberBindings.fiber_start(options, out));
      return out.value;
    });
    _handle = handle;
    _processHasNode = true;
  }

  String nodeInfoJson() => _stringCall(fiberBindings.fiber_node_info);

  String listPeersJson() => _stringCall(fiberBindings.fiber_list_peers);

  /// Idempotent. fiber_stop consumes the handle, so it is cleared first.
  void stop() {
    final h = _handle;
    if (h == null) return;
    _handle = null;
    _processHasNode = false;
    checkStatus(fiberBindings.fiber_stop(h));
  }

  String _stringCall(
    FiberFfiStatus Function(Pointer<FiberHandle>, Pointer<Pointer<Char>>) call,
  ) {
    final h = _handle;
    if (h == null) throw const FiberStateException('node is not running');
    return using((arena) {
      final out = arena<Pointer<Char>>();
      // ignore: cascade_invocations
      out.value = nullptr;
      // TODO(abdulrasheed): should be converted to cascading?
      checkStatus(call(h, out));
      return takeFiberString(out.value);
    });
  }
}
