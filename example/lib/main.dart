import 'dart:ffi';

import 'package:ffi/ffi.dart';
import 'package:fiber_native/fiber_native.dart' as fiber_native;
import 'package:material_ui/material_ui.dart';

void main() => runApp(const MaterialApp(home: Home()));

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  String _out = 'not called';

  void _call() {
    try {
      final fib = fiber_native.FiberFFI(DynamicLibrary.open('libfiber_ffi.so'));
      final v = fib.fiber_version().cast<Utf8>().toDartString();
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
