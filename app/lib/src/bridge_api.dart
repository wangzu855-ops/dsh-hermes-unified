import 'dart:convert';

import 'package:http/http.dart' as http;

class BridgeApi {
  final String baseUrl;
  final String token;

  BridgeApi({this.baseUrl = 'http://127.0.0.1:3080', this.token = ''});

  Map<String, String> get headers => {
        'content-type': 'application/json',
        'x-hermes-token': token,
      };

  Future<Map<String, dynamic>> runTask(Map<String, dynamic> task) async {
    final response = await http.post(
      Uri.parse('$baseUrl/hermes/tasks'),
      headers: headers,
      body: jsonEncode(task),
    );
    return _decode(response.body);
  }

  Future<Map<String, dynamic>> status(String taskId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/hermes/tasks/${Uri.encodeComponent(taskId)}'),
      headers: headers,
    );
    return _decode(response.body);
  }

  Future<Map<String, dynamic>> result(String taskId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/hermes/results/${Uri.encodeComponent(taskId)}'),
      headers: headers,
    );
    return _decode(response.body);
  }

  Map<String, dynamic> _decode(String body) {
    if (body.isEmpty) return {};
    final value = jsonDecode(body);
    if (value is Map<String, dynamic>) return value;
    return {'value': value};
  }
}
