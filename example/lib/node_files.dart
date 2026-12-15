import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';

class NodePaths {
  const NodePaths({required this.configPath, required this.databasePrefix});
  final String configPath;
  final String databasePrefix;
}

String normalizeKeyHex(String input) {
  var k = input.trim();
  if (k.startsWith('0x') || k.startsWith('0X')) k = k.substring(2);
  if (!RegExp(r'^[0-9a-fA-F]{64}$').hasMatch(k)) {
    throw const FormatException(
      'CKB key must be 32 bytes of hex (64 characters)',
    );
  }
  return k.toLowerCase();
}

Future<NodePaths> prepareNodeFiles({required String ckbKeyHex}) async {
  final base = await getApplicationSupportDirectory();

  // TODO(abdulrasheed): The config must be a real file path, not a
  // Flutter asset.
  final config = File('${base.path}/fiber_config.yml');
  await config.writeAsString(
    await rootBundle.loadString('assets/fiber_config.yml'),
  );

  final prefix = Directory('${base.path}/fiber-data');
  final ckbDir = Directory('${prefix.path}/ckb')..createSync(recursive: true);

  // NOTE(abdulrasheed): Write the key only if absent: after the first
  // successful start, Fiber encrypts this file in place, so overwriting
  // it would break that state.
  final keyFile = File('${ckbDir.path}/key');
  if (!keyFile.existsSync()) {
    await keyFile.writeAsString(normalizeKeyHex(ckbKeyHex));
  }

  return NodePaths(configPath: config.path, databasePrefix: prefix.path);
}
