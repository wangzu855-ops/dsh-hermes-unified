import 'package:flutter/material.dart';

import '../bridge_api.dart';
import '../engine_manager.dart';

class TasksPage extends StatefulWidget {
  const TasksPage({super.key});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  final promptController = TextEditingController(
    text: '检查工作区并生成摘要',
  );
  final taskIdController = TextEditingController(text: 'task_001');
  final cwdController = TextEditingController(text: '/root/workspace');
  final presetController = TextEditingController(text: 'standard');

  String output = '尚未提交任务';
  bool busy = false;

  Future<void> submit() async {
    setState(() => busy = true);
    try {
      final token = await const EngineManager().readToken();
      final api = BridgeApi(token: token);
      final response = await api.runTask({
        'id': taskIdController.text.trim(),
        'prompt': promptController.text.trim(),
        'cwd': cwdController.text.trim(),
        'preset': presetController.text.trim(),
      });
      setState(() => output = response.toString());
    } catch (error) {
      setState(() => output = error.toString());
    } finally {
      setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Unified task board')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(controller: taskIdController, decoration: const InputDecoration(labelText: 'Task id')),
          const SizedBox(height: 12),
          TextField(controller: promptController, maxLines: 4, decoration: const InputDecoration(labelText: 'Prompt')),
          const SizedBox(height: 12),
          TextField(controller: cwdController, decoration: const InputDecoration(labelText: 'DSH cwd')),
          const SizedBox(height: 12),
          TextField(controller: presetController, decoration: const InputDecoration(labelText: 'Agent preset')),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: busy ? null : submit,
            child: Text(busy ? '提交中...' : '提交给 DSH'),
          ),
          const SizedBox(height: 20),
          Text(output),
        ],
      ),
    );
  }
}
