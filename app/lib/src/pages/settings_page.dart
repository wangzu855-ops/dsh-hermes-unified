import 'package:flutter/material.dart';

import '../engine_manager.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final manager = const EngineManager();
  String output = '';
  bool busy = false;

  Future<void> call(String script) async {
    setState(() => busy = true);
    final result = await manager.runScript(script);
    setState(() {
      output = result.toString();
      busy = false;
    });
  }

  Future<void> refreshHealth() async {
    final result = await manager.health();
    setState(() => output = result.toString());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Engine manager'),
        actions: [
          IconButton(onPressed: refreshHealth, icon: const Icon(Icons.health_and_safety)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final script in EngineManager.allowedScripts)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: OutlinedButton(
                onPressed: busy ? null : () => call(script),
                child: Text(script),
              ),
            ),
          const Divider(),
          SelectableText(output),
        ],
      ),
    );
  }
}
