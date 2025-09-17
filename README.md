
# Neuronic Senior Engineer Challenge — Complete Solution

This repo contains:
- **simulator/** Python WebSocket helmet simulator (from the assignment).
- **server/** Node.js logging API to store sessions/events.
- **app/** Flutter UI to control the helmet and send logs to the server.

> 🕒 Designed to be implemented within the 90‑minute assignment window. Clear separation of concerns, dependency injection, retry handling for dropped acks, and simple state management.

---

## Quick Start

### 0) Requirements
- Python 3.10+
- Node.js 18+
- Flutter 3.19+ (Dart 3.x)

### 1) Start the helmet simulator
```bash
cd simulator
python -m venv .venv && source .venv/bin/activate  # Windows: .venv\Scripts\activate
pip install -r requirements.txt
python simulator.py
# Simulator runs on: ws://localhost:8000
```

### 2) Start the Node server
```bash
cd server
npm install
npm start
# Server runs on: http://localhost:3000
```

### 3) Run the Flutter app
- If you **already have a Flutter project**, copy the `app/lib` and `app/pubspec.yaml` into it.
- Or **create** a new project quickly, then replace:
```bash
flutter create neuronic_app
cp -r app/lib neuronic_app/
cp app/pubspec.yaml neuronic_app/
cd neuronic_app
flutter pub get
flutter run
```
> On Android Emulator, the host machine is `10.0.2.2` (not `localhost`). In the app header, set:
> - **WS Host**: `ws://10.0.2.2:8000`
> - **API Base**: `http://10.0.2.2:3000`
> On iOS Simulator or desktop Flutter: you can keep `localhost`.

---

## Architecture Overview

### Flutter (app/)
- **Dependency Injection:** `HelmetApi` interface + `WebSocketHelmetApi` implementation injected into `AppState`.
- **State Management:** A single `ChangeNotifier` (`AppState`) keeps `connection`, `program`, `lastCommand`, `logs`, and exposes high‑level intent methods (`pair`, `start`, `pause`, `continue`, `stop`). 
- **Retry Mechanism:** `sendWithAck()` retries with exponential backoff for dropped acks (20% drop simulated).
- **Resilience:** Handles auto `stop` after 60s from simulator; updates program state accordingly.
- **Observability:** Sends user + command + timestamps to Node API.

### Node Server (server/)
- **Endpoints:** `POST /pair|/start|/pause|/continue|/stop`, `POST /events` (generic), `GET /sessions`.
- **Storage:** In‑memory list + append‑only `sessions.jsonl` file for persistence.
- **CORS:** Enabled for mobile dev.
- **Health:** `GET /health`.

---

## Testing Tips
- Try spamming **Start/Pause/Continue/Stop**—you'll see retries kick in if an ack is dropped.
- Let the session run 60s to observe the **auto stop** message from simulator and state reflect in UI.
- Call `GET /sessions` to verify logs are captured.

---

## Notes
- Code is small, readable, and oriented for quick iteration.
- If time permits, add unit tests by swapping `HelmetApi` with a `FakeHelmetApi`.

## Commit History
See COMMIT_HISTORY.md for the intended steps.
