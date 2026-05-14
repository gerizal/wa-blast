const express = require("express");
const qrcode = require("qrcode");
const { Client, LocalAuth, MessageMedia } = require("whatsapp-web.js");
const path = require("path");
const fs = require("fs");

const app = express();
app.use(express.json());

const PORT = process.env.WA_SERVICE_PORT || 3001;
const AUTH_DIR = path.join(__dirname, ".wwebjs_auth");

// In-memory store per userId
const clients = {};   // userId -> Client instance
const qrCodes = {};   // userId -> base64 QR image
const statuses = {};  // userId -> 'disconnected' | 'connecting' | 'connected' | 'failed'

function getOrCreateClient(userId) {
  if (clients[userId]) return clients[userId];

  const client = new Client({
    authStrategy: new LocalAuth({
      clientId: `user_${userId}`,
      dataPath: AUTH_DIR,
    }),
    puppeteer: {
      headless: true,
      args: [
        "--no-sandbox",
        "--disable-setuid-sandbox",
        "--disable-dev-shm-usage",
        "--disable-accelerated-2d-canvas",
        "--no-first-run",
        "--no-zygote",
        "--disable-gpu",
      ],
    },
  });

  client.on("qr", async (qr) => {
    try {
      const qrImage = await qrcode.toDataURL(qr);
      qrCodes[userId] = qrImage;
      statuses[userId] = "connecting";
      console.log(`[user ${userId}] QR code generated`);
    } catch (e) {
      console.error(`[user ${userId}] QR error:`, e.message);
    }
  });

  client.on("ready", () => {
    statuses[userId] = "connected";
    qrCodes[userId] = null;
    console.log(`[user ${userId}] WhatsApp connected`);
  });

  client.on("auth_failure", () => {
    statuses[userId] = "failed";
    console.log(`[user ${userId}] Auth failed`);
  });

  client.on("disconnected", () => {
    statuses[userId] = "disconnected";
    qrCodes[userId] = null;
    delete clients[userId];
    console.log(`[user ${userId}] Disconnected`);
  });

  clients[userId] = client;
  statuses[userId] = "connecting";
  client.initialize();

  return client;
}

// POST /api/connect/:userId — start WA session
app.post("/api/connect/:userId", (req, res) => {
  const { userId } = req.params;
  // Reset state jika mau reconnect
  if (clients[userId]) {
    clients[userId].destroy().catch(() => {});
    delete clients[userId];
  }
  qrCodes[userId] = null;
  statuses[userId] = "connecting";

  getOrCreateClient(userId);
  res.json({ ok: true, status: "connecting" });
});

// GET /api/status/:userId — get status + QR
app.get("/api/status/:userId", (req, res) => {
  const { userId } = req.params;
  res.json({
    status: statuses[userId] || "disconnected",
    qr_code: qrCodes[userId] || null,
  });
});

// DELETE /api/disconnect/:userId
app.delete("/api/disconnect/:userId", async (req, res) => {
  const { userId } = req.params;
  if (clients[userId]) {
    await clients[userId].logout().catch(() => {});
    await clients[userId].destroy().catch(() => {});
    delete clients[userId];
  }
  statuses[userId] = "disconnected";
  qrCodes[userId] = null;
  res.json({ ok: true });
});

// POST /api/send — send message
app.post("/api/send", async (req, res) => {
  const { user_id, phone, message, media_path, media_type } = req.body;

  const client = clients[user_id];
  if (!client || statuses[user_id] !== "connected") {
    return res.status(400).json({ ok: false, error: "WhatsApp not connected" });
  }

  const chatId = phone.replace(/\D/g, "") + "@c.us";

  try {
    if (media_path && fs.existsSync(media_path)) {
      const media = MessageMedia.fromFilePath(media_path);
      await client.sendMessage(chatId, media, { caption: message });
    } else {
      await client.sendMessage(chatId, message);
    }
    res.json({ ok: true });
  } catch (e) {
    console.error(`[user ${user_id}] Send error to ${phone}:`, e.message);
    res.status(500).json({ ok: false, error: e.message });
  }
});

// Health check
app.get("/health", (req, res) => res.json({ ok: true }));

app.listen(PORT, () => {
  console.log(`WA Service running on port ${PORT}`);
});
