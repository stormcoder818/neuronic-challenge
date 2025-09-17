
import 'dart:async';

abstract class HelmetApi {
  Future<void> connect(String url);
  Future<void> disconnect();
  Future<String?> sendWithAck(String command, {Duration timeout, int maxRetries});
  Stream<String> get statusStream; // emits raw status values: 'connected','start','pause','continue','stop', 'not_connected', 'not_running', 'not_paused'
  bool get isConnected;
}
