// ignore_for_file: document_ignores

import 'dart:ffi';

import 'package:ffi/ffi.dart';

// ignore: avoid_private_typedef_functions
typedef _SetenvC = Int32 Function(Pointer<Utf8>, Pointer<Utf8>, Int32);
// ignore: avoid_private_typedef_functions
typedef _SetenvDart = int Function(Pointer<Utf8>, Pointer<Utf8>, int);

/// Call before fiber_start.
void setProcessEnv(String name, String value) {
  final setenv = DynamicLibrary.process().lookupFunction<_SetenvC, _SetenvDart>(
    'setenv',
  );
  using((arena) {
    final rc = setenv(
      name.toNativeUtf8(allocator: arena),
      value.toNativeUtf8(allocator: arena),
      1,
    );
    if (rc != 0) throw StateError('setenv failed for $name');
  });
}
