
import 'dart:convert';
import 'package:http/http.dart' as http;

class LoggerService {
  final String baseUrl;
  final String userId;
  LoggerService({required this.baseUrl, required this.userId});

  Future<void> logCommand(String command) async {
    final uri = Uri.parse('$baseUrl/events');
    final body = json.encode({
      'user': userId,
      'command': command,
    });
    final res = await http.post(uri, headers: {'Content-Type': 'application/json'}, body: body);
    if (res.statusCode >= 400) {
      // ignore errors for robustness in the demo
    }
  }
}
