// server-api/routes/accessGroups.js
//
// Viewer groups (BishopRobertson.TV: "Partners"). Mounted at /api/access-groups.
//
//   GET  /                          groups this ministry uses  [{ key, label }]
//   GET  /:key/members              ids of users in the group  (staff with the Users area)
//   PUT  /:key/members/:userId      { member: true|false }      (staff with the Users area)

const express = require("express");
const db = require("../db");
const { requireArea } = require("../lib/teamAccess");
const groups = require("../lib/accessGroups");

const router = express.Router();
const usersStaff = requireArea("support"); // same area as Admin > Users

function knownKey(req, res) {
  const key = String(req.params.key || "").toLowerCase();
  if (!groups.isKnownGroup(key)) {
    res.status(404).json({ ok: false, message: "Unknown group" });
    return null;
  }
  return key;
}

router.get("/", (_req, res) => {
  res.json({ ok: true, groups: groups.configuredGroups() });
});

router.get("/:key/members", usersStaff, async (req, res) => {
  try {
    const key = knownKey(req, res);
    if (!key) return;
    await groups.ensureSchema();
    const r = await db.query(
      `SELECT id FROM users WHERE $1 = ANY(access_groups) ORDER BY id`,
      [key],
    );
    res.json({ ok: true, group: key, ids: r.rows.map((x) => x.id) });
  } catch (e) {
    console.error("[access-groups] members", e.message);
    res.status(500).json({ ok: false, message: "Could not load the group" });
  }
});

router.put("/:key/members/:userId", usersStaff, async (req, res) => {
  try {
    const key = knownKey(req, res);
    if (!key) return;
    const userId = Number(req.params.userId);
    if (!Number.isInteger(userId) || userId <= 0)
      return res.status(400).json({ ok: false, message: "Invalid user" });
    const member = req.body?.member === true || req.body?.member === "true";
    await groups.ensureSchema();
    const r = await db.query(
      member
        ? `UPDATE users SET access_groups = array_append(array_remove(access_groups, $1), $1)
            WHERE id = $2 RETURNING id, access_groups`
        : `UPDATE users SET access_groups = array_remove(access_groups, $1)
            WHERE id = $2 RETURNING id, access_groups`,
      [key, userId],
    );
    if (!r.rowCount) return res.status(404).json({ ok: false, message: "User not found" });
    res.json({ ok: true, id: r.rows[0].id, groups: r.rows[0].access_groups });
  } catch (e) {
    console.error("[access-groups] update", e.message);
    res.status(500).json({ ok: false, message: "Could not update the group" });
  }
});

module.exports = router;
