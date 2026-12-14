import 'dart:ffi';

import 'package:ffi/ffi.dart';
import 'package:fiber_native/fiber_native.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const MaterialApp(home: Home()));

/// Read the thread-local error.
///
/// **WARN**: This is to be called it right after a failed
/// call, on the same thread.
String lastFiberError() => using((arena) {
  const cap = 4096;
  final buf = arena<Char>(cap);
  final len = fiberBindings.fiber_last_error_message(buf, cap);
  return len == 0 ? '' : buf.cast<Utf8>().toDartString();
});

/// Copy a library-allocated string into Dart, then free it.
String takeFiberString(Pointer<Char> p) {
  try {
    return p.cast<Utf8>().toDartString();
  } finally {
    fiberBindings.fiber_string_free(p);
  }
}

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  String _out = 'not called';

  void _call() {
    try {
      final v = fiberBindings.fiber_version().cast<Utf8>().toDartString();
      setState(() => _out = 'fiber_version: $v');
    } on Exception catch (e) {
      setState(() => _out = 'failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Fiber example')),
    body: Center(child: Text(_out)),
    floatingActionButton: FloatingActionButton(
      onPressed: _call,
      child: const Icon(Icons.play_arrow),
    ),
  );
}
