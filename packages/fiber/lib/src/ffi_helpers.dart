import 'dart:ffi';
import 'dart:math' as math;

import 'package:ffi/ffi.dart';
import 'package:fiber/src/errors.dart';
import 'package:fiber_native/fiber_native.dart';

void checkStatus(FiberFfiStatus status) {
  if (status == FiberFfiStatus.FIBER_FFI_STATUS_OK) return;
  throw FiberNativeException(status, lastFiberError());
}

/// Thread-local: call right after the failing call, on the same thread.
String lastFiberError() => using((arena) {
  const cap = 4096;
  final buf = arena<Char>(cap);
  final len = fiberBindings.fiber_last_error_message(buf, cap);
  if (len == 0) return '';
  return buf.cast<Utf8>().toDartString(length: math.min(len, cap - 1));
});

/// Copy a library-allocated string into Dart, then free it with the
/// library's own deallocator (never malloc.free).
String takeFiberString(Pointer<Char> p) {
  if (p.address == 0) {
    throw const FiberStateException('native call returned no string');
  }
  try {
    return p.cast<Utf8>().toDartString();
  } finally {
    fiberBindings.fiber_string_free(p);
  }
}
