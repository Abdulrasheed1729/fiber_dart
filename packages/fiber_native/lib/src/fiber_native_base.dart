import 'dart:ffi';

import 'package:fiber_native/generated/fiber_ffi.g.dart';

final fiberBindings = FiberFFI(DynamicLibrary.open('libfiber_ffi.so'));
