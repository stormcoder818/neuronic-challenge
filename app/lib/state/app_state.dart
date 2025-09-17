
import 'dart:async';
import 'package:flutter/foundation.dart';
import '../services/helmet_api.dart';
import '../services/logger_service.dart';

enum ConnectionPhase { disconnected, pairing, connected }
enum ProgramPhase { idle, running, paused }

class AppState extends ChangeNotifier {
  final HelmetApi api;
  final LoggerService logger;

  ConnectionPhase _connection = ConnectionPhase.disconnected;
  ProgramPhase _program = ProgramPhase.idle;
  String _lastCommand = '—';
  String _statusLine = 'Disconnected';
  StreamSubscription<String>? _sub;

  String get statusLine => _statusLine;
  String get lastCommand => _lastCommand;
  ConnectionPhase get connection => _connection;
  ProgramPhase get program => _program;

  AppState({required this.api, required this.logger}) {
    _sub = api.statusStream.listen(_onDeviceStatus);
  }

  void _onDeviceStatus(String status) {
    if (status == 'connected') {
      _connection = ConnectionPhase.connected;
      _statusLine = 'Connected';
    } else if (status == 'disconnected') {
      _connection = ConnectionPhase.disconnected;
      _statusLine = 'Disconnected';
      _program = ProgramPhase.idle;
    } else if (status == 'start') {
      _program = ProgramPhase.running;
      _statusLine = 'Running';
    } else if (status == 'pause') {
      _program = ProgramPhase.paused;
      _statusLine = 'Paused';
    } else if (status == 'continue') {
      _program = ProgramPhase.running;
      _statusLine = 'Running';
    } else if (status == 'stop') {
      _program = ProgramPhase.idle;
      _statusLine = 'Stopped';
    } else if (status == 'not_connected') {
      _statusLine = 'Device not connected';
    }
    notifyListeners();
  }

  Future<void> connect(String wsUrl) async {
    await api.connect(wsUrl);
    _connection = ConnectionPhase.pairing;
    notifyListeners();
    final ack = await api.sendWithAck('pair');
    if (ack == 'connected') {
      _connection = ConnectionPhase.connected;
    } else {
      _connection = ConnectionPhase.disconnected;
    }
    notifyListeners();
    await logger.logCommand('pair');
  }

  Future<void> start() async {
    _lastCommand = 'start';
    notifyListeners();
    final ack = await api.sendWithAck('start');
    if (ack == null) {
      _statusLine = 'Start retry failed';
    } else {
      await logger.logCommand('start');
    }
    notifyListeners();
  }

  Future<void> pause() async {
    _lastCommand = 'pause';
    notifyListeners();
    final ack = await api.sendWithAck('pause');
    if (ack != null) await logger.logCommand('pause');
    notifyListeners();
  }

  Future<void> cont() async {
    _lastCommand = 'continue';
    notifyListeners();
    final ack = await api.sendWithAck('continue');
    if (ack != null) await logger.logCommand('continue');
    notifyListeners();
  }

  Future<void> stop() async {
    _lastCommand = 'stop';
    notifyListeners();
    final ack = await api.sendWithAck('stop');
    if (ack != null) await logger.logCommand('stop');
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
