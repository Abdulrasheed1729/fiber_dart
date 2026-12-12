import 'dart:io';

import 'package:code_assets/code_assets.dart';
import 'package:hooks/hooks.dart';

/// Must match the generated bindings path under lib/ and the ffigen `asset-id`.
const _assetName = 'lib/generated/fiber_ffi.g.dart';

Future<void> main(List<String> args) async {
  await build(args, (input, output) async {
    if (!input.config.buildCodeAssets) return;

    final code = input.config.code;
    final abiDir = switch ((code.targetOS, code.targetArchitecture)) {
      (OS.android, Architecture.arm64) => 'android/arm64-v8a',
      (OS.android, Architecture.x64) => 'android/x86_64',
      _ => throw UnsupportedError(
        'fiber_native: unsupported target '
        '${code.targetOS}/${code.targetArchitecture}',
      ),
    };

    final lib = input.packageRoot.resolve('artifacts/$abiDir/libfiber_ffi.so');
    if (!File.fromUri(lib).existsSync()) {
      throw StateError('Missing native library: ${lib.toFilePath()}');
    }

    output.assets.code.add(
      CodeAsset(
        package: input.packageName,
        name: _assetName,
        linkMode: DynamicLoadingBundled(),
        file: lib,
      ),
    );
    output.dependencies.add(lib);
  });
}
