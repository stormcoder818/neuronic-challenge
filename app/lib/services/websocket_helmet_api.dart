
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'helmet_api.dart';

class WebSocketHelmetApi implements HelmetApi {
  WebSocket? _socket;
  final _controller = StreamController<String>.broadcast();
  final _incomingBuffer = StreamController<String>.broadcast();

  bool _connected = false;
  @override
  bool get isConnected => _connected;

  @override
  Stream<String> get statusStream => _controller.stream;

  @override
  Future<void> connect(String url) async {
    if (_socket != null) {
      await disconnect();
    }
    _socket = await WebSocket.connect(url);
    _socket!.listen((event) {
      try {
        final data = json.decode(event);
        final status = data['status']?.toString();
        if (status != null) {
          _controller.add(status);
          _incomingBuffer.add(status); // for ack waits
          if (status == 'connected') {
            _connected = true;
          }
          if (status == 'stop') {
            // device auto-stopped after 60 seconds
          }
        }
      } catch (_) {
        // ignore invalid json
      }
    }, onDone: () {
      _connected = false;
      _controller.add('disconnected');
    }, onError: (err) {
      _connected = false;
      _controller.add('error');
    });
  }

  @override
  Future<void> disconnect() async {
    await _socket?.close();
    _socket = null;
    _connected = false;
  }

  Future<void> _send(String command) async {
    if (_socket == null) {
      throw StateError('Not connected');
    }
    final payload = json.encode({'command': command});
    _socket!.add(payload);
  }

  Future<String?> _waitForAck(Set<String> expected, Duration timeout) async {
    try {
      return await _incomingBuffer.stream.firstWhere(
        (value) => expected.contains(value),
      ).timeout(timeout);
    } on TimeoutException {
      return null;
    }
  }

  @override
  Future<String?> sendWithAck(String command, {Duration timeout = const Duration(seconds: 2), int maxRetries = 3}) async {
    final expected = <String>{};
    if (command == 'pair') {
      expected.add('connected');
    } else {
      expected.add(command);
    }

    int attempt = 0;
    while (attempt < maxRetries) {
      attempt += 1;
      await _send(command);
      final ack = await _waitForAck(expected, timeout);
      if (ack != null) return ack;
      // exponential backoff
      final backoff = Duration(milliseconds: 300 * (1 << (attempt - 1)));
      await Future.delayed(backoff);
    }
    return null;
  }
}
