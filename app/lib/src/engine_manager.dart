import 'package:flutter/services.dart';

class EngineManager {
  static const MethodChannel _channel = MethodChannel('dsh_hermes_unified/engine');

  const EngineManager();

  static const Set<String> allowedScripts = {
    'bootstrap.sh',
    'install-hermes.sh',
    'install-bridge.sh',
    'start-dsh.sh',
    'stop-dsh.sh',
    'start-hermes.sh',
    'stop-hermes.sh',
    'health.sh',
  };

  Future<String> appHome() async {
    return await _channel.invokeMethod<String>('appHome') ?? '';
  }

  Future<String> readToken() async {
    return await _channel.invokeMethod<String>('readToken') ?? '';
  }

  Future<Map<String, dynamic>> runScript(
    String script, {
    List<String> args = const [],
  }) async {
    if (!allowedScripts.contains(script)) {
      return {'ok': false, 'exitCode': 2, 'output': 'script_not_allowed'};
    }
    final result = await _channel.invokeMethod<Map<dynamic, dynamic>>('runScript', {
      'script': script,
      'args': args,
    });
    if (result == null) {
      return {'ok': false, 'exitCode': 3, 'output': 'empty_result'};
    }
    return Map<String, dynamic>.from(result);
  }

  Future<Map<String, dynamic>> health() async {
    final result = await _channel.invokeMethod<Map<dynamic, dynamic>>('health');
    if (result == null) {
      return {'ok': false, 'output': 'empty_result'};
    }
    return Map<String, dynamic>.from(result);
  }
}
