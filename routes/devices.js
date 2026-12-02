// server-api/routes/devices.js
//
// Signing in a TV (Fire TV, Android TV, Samsung, LG…) — the standard "TV shows
// a code" flow:
//   1. TV:      POST /devices/pair          → shows user_code (+ QR to the link)
//   2. Viewer:  opens <site>/#/activate, signs in, enters the code
//               POST /devices/activate      (signed in)
//   3. TV:      GET  /devices/poll          → { token, refresh_token } once linked
//   4. TV:      POST /devices/refresh       → a fresh 1-day token, every day
// Viewers manage their TVs in My Account › Mobile & TV apps:
//   GET /devices · PATCH /devices/:id {name} · DELETE /devices/:id
// Removing a TV disables its refresh key, so it is signed out within a day.
const express = require("express");
const router = express.Router();
const db = require("../db");
const crypto = require("crypto");
const jwt = require("jsonwebtoken");
const { requireAuth } = require("../middleware/auth");

const ACCESS_TTL = "1d"; // TV sign-in pass, renewed daily with the refresh key
const PAIR_MINUTES = 10; // a code on the TV screen stays valid this long
const POLL_SECONDS = 5;
const ALPHABET = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"; // no 0/O, 1/I/L
const secret = () => process.env.JWT_SECRET;

/* ───────── schema ───────── */
let ready = null;
function ensureDeviceTable() {
  if (!ready) {
    ready = (async () => {
      await db.query(`
        CREATE TABLE IF NOT EXISTS device_links (
          id SERIAL PRIMARY KEY,
          device_code TEXT UNIQUE NOT NULL,
          user_code   TEXT UNIQUE NOT NULL,
          user_id     INTEGER,
          status      TEXT NOT NULL DEFAULT 'pending',
          device_type TEXT,
          created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
          expires_at  TIMESTAMPTZ NOT NULL
        )`);
      // status: pending → linked (code entered) → active (TV signed in)
      //         → revoked (removed by the viewer) · expired (code not used)
      await db.query(`
        ALTER TABLE device_links
          ADD COLUMN IF NOT EXISTS name TEXT,
          ADD COLUMN IF NOT EXISTS refresh_hash TEXT,
          ADD COLUMN IF NOT EXISTS linked_at TIMESTAMPTZ,
          ADD COLUMN IF NOT EXISTS last_seen_at TIMESTAMPTZ,
          ADD COLUMN IF NOT EXISTS revoked_at TIMESTAMPTZ`);
      await db.query(
        "CREATE INDEX IF NOT EXISTS idx_device_links_codes ON device_links (device_code, user_code)",
      );
      await db.query(
        "CREATE INDEX IF NOT EXISTS idx_device_links_user ON device_links (user_id, status)",
      );
    })().catch((e) => {
      ready = null;
      throw e;
    });
  }
  return ready;
}

/* ───────── helpers ───────── */
const randomToken = (bytes) => crypto.randomBytes(bytes).toString("base64url");
const sha256 = (s) =>
  crypto.createHash("sha256").update(String(s)).digest("hex");
function humanCode(len = 6) {
  let s = "";
  for (let i = 0; i < len; i += 1)
    s += ALPHABET[crypto.randomInt(ALPHABET.length)];
  return s;
}
const cleanCode = (v) =>
  String(v || "")
    .toUpperCase()
    .replace(/[^A-Z0-9]/g, "")
    .slice(0, 12);
const TYPES = [
  "firetv",
  "androidtv",
  "googletv",
  "samsung",
  "lg",
  "appletv",
  "roku",
  "web",
];
const LABEL = {
  firetv: "Fire TV",
  androidtv: "Android TV",
  googletv: "Google TV",
  samsung: "Samsung TV",
  lg: "LG TV",
  appletv: "Apple TV",
  roku: "Roku",
  web: "TV browser",
};
const cleanType = (v) =>
  TYPES.includes(String(v || "").toLowerCase())
    ? String(v).toLowerCase()
    : "web";
const cleanName = (v) =>
  String(v || "")
    .replace(/[\u0000-\u001f]/g, "")
    .trim()
    .slice(0, 60);

async function accessTokenFor(row) {
  const { rows } = await db.query(
    "SELECT id, email, role FROM users WHERE id = $1",
    [row.user_id],
  );
  const u = rows[0];
  if (!u) return null;
  return jwt.sign(
    {
      id: u.id,
      email: u.email,
      role: u.role || "user",
      device_id: row.id,
      kind: "tv",
    },
    secret(),
    { expiresIn: ACCESS_TTL },
  );
}

// Viewers entering codes: at most 10 tries in 10 minutes each.
const attempts = new Map();
function tooManyTries(userId) {
  const now = Date.now();
  const list = (attempts.get(userId) || []).filter(
    (t) => now - t < 10 * 60 * 1000,
  );
  list.push(now);
  attempts.set(userId, list);
  return list.length > 10;
}

/* ───────── 1. TV asks for a code ───────── */
router.post("/pair", async (req, res) => {
  try {
    await ensureDeviceTable();
    const type = cleanType(req.body?.device_type);
    const expires = new Date(Date.now() + PAIR_MINUTES * 60 * 1000);
    let row = null;
    for (let tries = 0; tries < 5 && !row; tries += 1) {
      try {
        const r = await db.query(
          `INSERT INTO device_links (device_code, user_code, device_type, name, expires_at)
           VALUES ($1,$2,$3,$4,$5) RETURNING *`,
          [
            randomToken(24),
            humanCode(6),
            type,
            cleanName(req.body?.device_name) || LABEL[type],
            expires,
          ],
        );
        row = r.rows[0];
      } catch (e) {
        if (e.code !== "23505") throw e; // code already in use → try another
      }
    }
    if (!row) return res.status(503).json({ message: "Please try again." });
    res.json({
      device_code: row.device_code,
      user_code: row.user_code,
      expires_at: row.expires_at,
      expires_in: PAIR_MINUTES * 60,
      poll_interval: POLL_SECONDS,
    });
  } catch (e) {
    console.error("POST /devices/pair error:", e);
    res.status(500).json({ message: "Failed to create pairing" });
  }
});

/* ───────── 2. Viewer enters the code (signed in) ───────── */
router.post("/activate", requireAuth, async (req, res) => {
  try {
    await ensureDeviceTable();
    const userId = req.user?.id;
    if (!userId)
      return res.status(401).json({ message: "Please sign in first." });
    if (req.user?.device_id)
      return res
        .status(403)
        .json({ message: "Sign in on a phone or computer to add a TV." });
    if (tooManyTries(userId))
      return res
        .status(429)
        .json({ message: "Too many tries. Wait a few minutes and try again." });
    const code = cleanCode(req.body?.user_code || req.body?.code);
    if (code.length !== 6)
      return res
        .status(400)
        .json({ message: "Enter the 6-character code shown on your TV." });
    const { rows } = await db.query(
      `UPDATE device_links SET status='linked', user_id=$1, linked_at=NOW()
        WHERE user_code=$2 AND status='pending' AND expires_at > NOW()
        RETURNING id, device_type, name`,
      [userId, code],
    );
    if (!rows[0])
      return res.status(404).json({
        message:
          "That code isn't valid or has expired. Check the code on your TV, or start again on the TV for a new one.",
      });
    res.json({
      ok: true,
      device: {
        id: rows[0].id,
        name: rows[0].name,
        device_type: rows[0].device_type,
      },
    });
  } catch (e) {
    console.error("POST /devices/activate error:", e);
    res.status(500).json({ message: "Failed to activate device" });
  }
});

/* ───────── 3. TV waits for the viewer ───────── */
router.get("/poll", async (req, res) => {
  try {
    await ensureDeviceTable();
    const code = String(req.query.device_code || "");
    if (!code) return res.status(400).json({ message: "device_code required" });
    const { rows } = await db.query(
      "SELECT * FROM device_links WHERE device_code=$1 LIMIT 1",
      [code],
    );
    const row = rows[0];
    if (!row) return res.status(404).json({ status: "not_found" });
    if (row.status === "pending") {
      if (new Date(row.expires_at) < new Date())
        return res.json({ status: "expired" });
      return res.json({ status: "pending", poll_interval: POLL_SECONDS });
    }
    if (row.status !== "linked") return res.json({ status: "expired" }); // already used or removed

    // Hand out the sign-in exactly once: linked → active.
    const refresh = randomToken(32);
    const upd = await db.query(
      `UPDATE device_links SET status='active', refresh_hash=$2, last_seen_at=NOW()
        WHERE id=$1 AND status='linked' RETURNING *`,
      [row.id, sha256(refresh)],
    );
    if (!upd.rows[0]) return res.json({ status: "expired" });
    const token = await accessTokenFor(upd.rows[0]);
    if (!token) return res.json({ status: "expired" });
    const u = (
      await db.query("SELECT id, name, email FROM users WHERE id=$1", [
        row.user_id,
      ])
    ).rows[0];
    res.json({ status: "linked", token, refresh_token: refresh, user: u });
  } catch (e) {
    console.error("GET /devices/poll error:", e);
    res.status(500).json({ message: "Polling failed" });
  }
});

/* ───────── 4. TV renews its sign-in ───────── */
router.post("/refresh", async (req, res) => {
  try {
    await ensureDeviceTable();
    const key = String(req.body?.refresh_token || "");
    if (key.length < 20) return res.status(400).json({ status: "invalid" });
    const { rows } = await db.query(
      `UPDATE device_links SET last_seen_at=NOW()
        WHERE refresh_hash=$1 AND status='active' RETURNING *`,
      [sha256(key)],
    );
    if (!rows[0])
      return res
        .status(401)
        .json({
          status: "revoked",
          message: "This TV was signed out. Sign in again.",
        });
    const token = await accessTokenFor(rows[0]);
    if (!token) return res.status(401).json({ status: "revoked" });
    res.json({ status: "ok", token });
  } catch (e) {
    console.error("POST /devices/refresh error:", e);
    res.status(500).json({ message: "Refresh failed" });
  }
});

/* ───────── My Account: the viewer's TVs ───────── */
router.get("/", requireAuth, async (req, res) => {
  try {
    await ensureDeviceTable();
    const { rows } = await db.query(
      `SELECT id, name, device_type, linked_at, last_seen_at
         FROM device_links
        WHERE user_id=$1 AND status='active'
        ORDER BY COALESCE(last_seen_at, linked_at) DESC`,
      [req.user.id],
    );
    res.json({
      ok: true,
      items: rows.map((r) => ({
        ...r,
        type_label: LABEL[r.device_type] || "TV",
      })),
    });
  } catch (e) {
    console.error("GET /devices error:", e);
    res.status(500).json({ message: "Could not load your TVs" });
  }
});

router.patch("/:id", requireAuth, async (req, res) => {
  try {
    await ensureDeviceTable();
    const name = cleanName(req.body?.name);
    if (!name) return res.status(400).json({ message: "Enter a name." });
    const { rows } = await db.query(
      `UPDATE device_links SET name=$3 WHERE id=$1 AND user_id=$2 AND status='active' RETURNING id, name`,
      [Number(req.params.id) || 0, req.user.id, name],
    );
    if (!rows[0]) return res.status(404).json({ message: "TV not found" });
    res.json({ ok: true, device: rows[0] });
  } catch (e) {
    res.status(500).json({ message: "Could not rename" });
  }
});

router.delete("/:id", requireAuth, async (req, res) => {
  try {
    await ensureDeviceTable();
    const { rows } = await db.query(
      `UPDATE device_links SET status='revoked', refresh_hash=NULL, revoked_at=NOW()
        WHERE id=$1 AND user_id=$2 AND status='active' RETURNING id`,
      [Number(req.params.id) || 0, req.user.id],
    );
    if (!rows[0]) return res.status(404).json({ message: "TV not found" });
    res.json({ ok: true });
  } catch (e) {
    res.status(500).json({ message: "Could not remove the TV" });
  }
});

module.exports = router;
module.exports.ensureDeviceTable = ensureDeviceTable;
