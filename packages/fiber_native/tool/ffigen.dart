import 'dart:io';

import 'package:ffigen/ffigen.dart';

FfiGenerator getConfig([Uri? packageRoot]) {
  packageRoot ??= Platform.script.resolve('../');
  return FfiGenerator(
    output: Output(
      dart: DartOutput(
        path: packageRoot.resolve('lib/generated/fiber_ffigen.dart'),
      ),
      style: const DynamicLibraryBindings(
        wrapperName: 'FiberFFI',
        wrapperDocComment: 'FFI bindings for Fiber.',
      ),
    ),
    input: Input(
      entryPoints: [
        packageRoot.resolve('headers/fiber_ffi.h'),
      ],
      //TODO(abdulrasheed): this only work on Linux
      compilerOptions: ['-I/usr/lib/clang/23/include'],
      include: (uri) => uri.path.endsWith('fiber_ffi.h'),
    ),
    visitors: [
      Visitor(
        func: (node) => node.isIncluded = true,
        struct: (node) => node.isIncluded = true,
        union: (node) => node.isIncluded = true,
        enumClass: (node) => node.isIncluded = true,
        global: (node) => node.isIncluded = true,
        macroConstant: (node) => node.isIncluded = true,
        typealias: (node) => node.isIncluded = .always,
      ),
    ],
  );
}

Future<void> main() async {
  await getConfig().generate();
}
