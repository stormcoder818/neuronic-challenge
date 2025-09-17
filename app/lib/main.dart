
import 'package:flutter/material.dart';
import 'services/helmet_api.dart';
import 'services/websocket_helmet_api.dart';
import 'services/logger_service.dart';
import 'state/app_state.dart';
import 'widgets/status_chip.dart';

void main() {
  runApp(const NeuronicApp());
}

class NeuronicApp extends StatelessWidget {
  const NeuronicApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Neuronic Helmet',
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const HomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final AppState state;
  final wsController = TextEditingController(text: "ws://localhost:8000");
  final apiController = TextEditingController(text: "http://localhost:3000");
  final userController = TextEditingController(text: "user123");

  @override
  void initState() {
    super.initState();
    final api = WebSocketHelmetApi();
    final logger = LoggerService(baseUrl: apiController.text, userId: userController.text);
    state = AppState(api: api, logger: logger);
    apiController.addListener(() {
      state.logger.baseUrl == apiController.text;
    });
  }

  @override
  void dispose() {
    state.dispose();
    wsController.dispose();
    apiController.dispose();
    userController.dispose();
    super.dispose();
  }

  Color _connColor(ConnectionPhase phase) {
    switch (phase) {
      case ConnectionPhase.connected: return Colors.green;
      case ConnectionPhase.pairing: return Colors.orange;
      case ConnectionPhase.disconnected: return Colors.red;
    }
  }

  Color _progColor(ProgramPhase phase) {
    switch (phase) {
      case ProgramPhase.idle: return Colors.grey;
      case ProgramPhase.running: return Colors.blue;
      case ProgramPhase.paused: return Colors.amber;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Neuronic Helmet Controller'),
      ),
      body: AnimatedBuilder(
        animation: state,
        builder: (context, _) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: wsController,
                        decoration: const InputDecoration(labelText: 'WS Host (simulator)', hintText: 'ws://localhost:8000'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: () => state.connect(wsController.text),
                      icon: const Icon(Icons.link),
                      label: const Text('Pair'),
                    )
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: apiController,
                        decoration: const InputDecoration(labelText: 'API Base (server)', hintText: 'http://localhost:3000'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: userController,
                        decoration: const InputDecoration(labelText: 'User ID'),
                        onChanged: (v) {},
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    StatusChip(label: 'Connection: ${state.connection.name}', color: _connColor(state.connection)),
                    StatusChip(label: 'Program: ${state.program.name}', color: _progColor(state.program)),
                    StatusChip(label: 'Last: ${state.lastCommand}', color: Colors.indigo),
                  ],
                ),
                const SizedBox(height: 16),
                Text('Status: ${state.statusLine}', style: const TextStyle(fontWeight: FontWeight.w600)),
                const Spacer(),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: state.connection == ConnectionPhase.connected ? state.start : null,
                        child: const Text('Start'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.tonal(
                        onPressed: state.program == ProgramPhase.running ? state.pause : null,
                        child: const Text('Pause'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.tonal(
                        onPressed: state.program == ProgramPhase.paused ? state.cont : null,
                        child: const Text('Continue'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: (state.program == ProgramPhase.running || state.program == ProgramPhase.paused) ? state.stop : null,
                        style: FilledButton.styleFrom(backgroundColor: Colors.red),
                        child: const Text('Stop'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
