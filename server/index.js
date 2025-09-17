
import express from "express";
import cors from "cors";
import fs from "fs";
import path from "path";
import morgan from "morgan";
import { fileURLToPath } from "url";

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const app = express();
const PORT = process.env.PORT || 3000;

app.use(cors());
app.use(express.json());
app.use(morgan("dev"));

const DATA_FILE = path.join(__dirname, "sessions.jsonl");
let sessions = [];

// Load existing
if (fs.existsSync(DATA_FILE)) {
  try {
    const lines = fs.readFileSync(DATA_FILE, "utf8").trim().split("\n").filter(Boolean);
    sessions = lines.map(line => JSON.parse(line));
    console.log(`[server] Loaded ${sessions.length} session events.`);
  } catch (err) {
    console.error("[server] Failed to read sessions.jsonl:", err.message);
  }
}

function persist(event) {
  const line = JSON.stringify(event) + "\n";
  fs.appendFile(DATA_FILE, line, (err) => {
    if (err) console.error("[server] Failed to persist:", err.message);
  });
}

function makeEvent(command, body) {
  const now = new Date().toISOString();
  const user = body?.user || "anonymous";
  const extra = body?.extra || {};
  return { user, command, timestamp: now, ...extra };
}

function genericHandler(command) {
  return (req, res) => {
    try {
      const event = makeEvent(command, req.body);
      sessions.push(event);
      persist(event);
      res.status(201).json({ ok: true, event });
    } catch (e) {
      res.status(400).json({ ok: false, error: e.message });
    }
  };
}

app.get("/health", (req, res) => res.json({ ok: true }));
app.get("/sessions", (req, res) => res.json({ ok: true, data: sessions }));

// Specific endpoints
app.post("/pair", genericHandler("pair"));
app.post("/start", genericHandler("start"));
app.post("/pause", genericHandler("pause"));
app.post("/continue", genericHandler("continue"));
app.post("/stop", genericHandler("stop"));

// Generic events endpoint if you prefer a single route
app.post("/events", (req, res) => {
  try {
    const { command } = req.body || {};
    if (!command) return res.status(400).json({ ok: false, error: "Missing command" });
    const event = makeEvent(command, req.body);
    sessions.push(event);
    persist(event);
    res.status(201).json({ ok: true, event });
  } catch (e) {
    res.status(400).json({ ok: false, error: e.message });
  }
});

app.listen(PORT, () => {
  console.log(`[server] Listening on http://localhost:${PORT}`);
});
