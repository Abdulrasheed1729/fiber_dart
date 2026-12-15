import 'dart:async';

import 'package:fiber/fiber.dart';
import 'package:fiber_example/node_files.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const MaterialApp(home: Home()));
const _testKey = String.fromEnvironment('FIBER_TEST_KEY');

const _testPassword = String.fromEnvironment('FIBER_TEST_PASSWORD');

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final _node = FiberNodeCore();
  final _log = <String>[];

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('Fiber POC · lib ${_node.nativeVersion}')),
    body: Column(
      children: [
        Wrap(
          spacing: 8,
          children: [
            ElevatedButton(
              onPressed: () => _run('start', _start),
              child: const Text('Start'),
            ),
            ElevatedButton(
              onPressed: () => _run('node info', _node.nodeInfoJson),
              child: const Text('Node info'),
            ),
            ElevatedButton(
              onPressed: () => _run('peers', _node.listPeersJson),
              child: const Text('Peers'),
            ),
            ElevatedButton(
              onPressed: () => _run('stop', () {
                _node.stop();
                return 'stopped';
              }),
              child: const Text('Stop'),
            ),
          ],
        ),
        Expanded(
          child: ListView(
            children: [
              for (final l in _log)
                ListTile(dense: true, title: SelectableText(l)),
            ],
          ),
        ),
      ],
    ),
  );

  void _add(String line) => setState(() => _log.insert(0, line));

  Future<void> _run(String label, FutureOr<String> Function() action) async {
    try {
      _add('$label: ${await action()}');
    } on FiberException catch (e) {
      _add('$label failed: $e');
    } catch (e) {
      _add('$label error: $e');
    }
  }

  Future<String> _start() async {
    if (_testKey.isEmpty || _testPassword.isEmpty) {
      throw StateError(
        'run with --dart-define=FIBER_TEST_KEY and FIBER_TEST_PASSWORD',
      );
    }
    final paths = await prepareNodeFiles(ckbKeyHex: _testKey);
    _node.start(
      FiberStartConfig(
        configPath: paths.configPath,
        databasePrefix: paths.databasePrefix,
        keyPassword: _testPassword,
      ),
    );
    return 'running';
  }
}
