import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class HermesPage extends StatefulWidget {
  const HermesPage({super.key});

  @override
  State<HermesPage> createState() => _HermesPageState();
}

class _HermesPageState extends State<HermesPage> {
  late final WebViewController controller;

  @override
  void initState() {
    super.initState();
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadRequest(Uri.parse('http://127.0.0.1:9119'));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hermes Agent'),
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
