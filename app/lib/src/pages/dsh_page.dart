import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class DshPage extends StatefulWidget {
  const DshPage({super.key});

  @override
  State<DshPage> createState() => _DshPageState();
}

class _DshPageState extends State<DshPage> {
  late final WebViewController controller;

  @override
  void initState() {
    super.initState();
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadRequest(Uri.parse('http://127.0.0.1:3080'));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('DSH / DeepSeek Harness'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => controller.reload(),
          ),
        ],
      ),
      body: WebViewWidget(controller: controller),
    );
  }
}
