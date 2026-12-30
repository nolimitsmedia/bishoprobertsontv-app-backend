// server-api/routes/accountDeletion.js — mounted at /api/account-deletion
//
//   GET  /         may I delete my account?   { ok } | { ok:false, reason }
//   POST /         { password, confirm: "DELETE" }  → deletes the account
//
// Signed in on the website only (a TV pass can't delete an account). The
// password is checked again even though the person is signed in.

const express = require("express");
const bcrypt = require("bcryptjs");
const db = require("../db");
const authenticate = require("../middleware/authenticate");
const { isDeviceToken } = require("../lib/teamAccess");
const deletion = require("../lib/accountDeletion");

const router = express.Router();

function websiteOnly(req, res, next) {
  if (isDeviceToken(req))
    return res.status(403).json({ ok: false, reason: "Delete your account on the website, not on a TV." });
  next();
}

router.get("/", authenticate, websiteOnly, async (req, res) => {
  try {
    res.json(await deletion.eligibility(req.user.id));
  } catch (e) {
    console.error("[account-deletion] check", e.message);
    res.status(500).json({ ok: false, reason: "Server error" });
  }
});

router.post("/", authenticate, websiteOnly, async (req, res) => {
  try {
    if (String(req.body?.confirm || "") !== "DELETE")
      return res.status(400).json({ ok: false, reason: 'Type DELETE to confirm.' });
    const r = await db.query(`SELECT password_hash, password FROM users WHERE id = $1`, [req.user.id]);
    const row = r.rows[0];
    if (!row) return res.status(404).json({ ok: false, reason: "Account not found." });
    const hash = row.password_hash || row.password || "";
    const pw = String(req.body?.password || "");
    let good = false;
    if (hash.startsWith("$2")) good = pw ? await bcrypt.compare(pw, hash) : false;
    else good = !!hash && pw === hash; // legacy plain text
    if (!good) return res.status(401).json({ ok: false, reason: "Password is not correct." });

    const out = await deletion.deleteAccount(req.user.id);
    if (!out.ok) return res.status(403).json(out);
    console.log("[account-deletion] user", req.user.id, "deleted", JSON.stringify(out.summary));
    res.json({ ok: true });
  } catch (e) {
    console.error("[account-deletion] delete", e.message);
    res.status(500).json({ ok: false, reason: "Couldn't delete the account. Nothing was changed." });
  }
});

module.exports = router;
