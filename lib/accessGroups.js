// server-api/lib/accessGroups.js
//
// Viewer groups (BishopRobertson.TV: "Partners").
//
// - A video with videos.access_group set (e.g. "partners") can be watched in
//   full only by staff, its uploader, and signed-in users whose
//   users.access_groups includes that group. Everyone else gets the free
//   preview and a "This video is for Partners" message.
// - Groups are named per ministry in ACCESS_GROUPS ("key:Label,key2:Label 2").
//   Default: partners:Partners.
// - The two columns are added on first use (no manual migration needed).

const db = require("../db");

const KEY_RE = /^[a-z0-9_-]{1,40}$/;

function configuredGroups() {
  const raw = String(process.env.ACCESS_GROUPS || "partners:Partners").trim();
  const out = [];
  for (const part of raw.split(",")) {
    const [k, ...rest] = part.split(":");
    const key = String(k || "").trim().toLowerCase();
    if (!KEY_RE.test(key)) continue;
    const label = rest.join(":").trim() || key.charAt(0).toUpperCase() + key.slice(1);
    if (!out.some((g) => g.key === key)) out.push({ key, label });
  }
  return out;
}

function groupLabel(key) {
  const g = configuredGroups().find((x) => x.key === key);
  return g ? g.label : key ? key.charAt(0).toUpperCase() + key.slice(1) : "";
}

function isKnownGroup(key) {
  return configuredGroups().some((g) => g.key === key);
}

let schemaPromise = null;
function ensureSchema() {
  if (!schemaPromise) {
    schemaPromise = (async () => {
      await db.query(
        `ALTER TABLE users ADD COLUMN IF NOT EXISTS access_groups TEXT[] NOT NULL DEFAULT '{}'`,
      );
      await db.query(`ALTER TABLE videos ADD COLUMN IF NOT EXISTS access_group TEXT`);
    })().catch((e) => {
      schemaPromise = null; // try again next time
      throw e;
    });
  }
  return schemaPromise;
}

async function userGroups(userId) {
  if (!userId) return [];
  await ensureSchema();
  const r = await db.query(`SELECT access_groups FROM users WHERE id = $1`, [userId]);
  const g = r.rows[0]?.access_groups;
  return Array.isArray(g) ? g : [];
}

// Is this a staff member who manages content (sees every video in full)?
function isStaffAccess(access) {
  if (!access) return false;
  if (access.isAdmin) return true;
  const roles = Array.isArray(access.teamRoles) ? access.teamRoles : [];
  return roles.some((r) => ["website", "content", "video_upload"].includes(r));
}

// Video's group, read fresh (rows selected before the column existed lack it).
async function videoGroup(videoId) {
  await ensureSchema();
  const r = await db.query(`SELECT access_group FROM videos WHERE id = $1`, [videoId]);
  const g = r.rows[0]?.access_group;
  return g ? String(g) : null;
}

/**
 * May this signed-in user watch the full video?
 * opts: { group, userId, staff, ownerOrAdmin }
 * Returns null when allowed, or { group, label } when the group blocks them.
 */
async function groupBlock({ group, userId, staff, ownerOrAdmin }) {
  if (!group) return null;
  if (staff || ownerOrAdmin) return null;
  const mine = await userGroups(userId);
  if (mine.includes(group)) return null;
  return { group, label: groupLabel(group) };
}

/**
 * One call for any route: may the person making this request watch video
 * `videoId` in full, as far as groups are concerned?
 * Returns null (allowed) or { group, label } (blocked).
 */
async function blockForRequest(req, videoId) {
  await ensureSchema();
  const r = await db.query(
    `SELECT access_group, created_by FROM videos WHERE id = $1`,
    [videoId],
  );
  const row = r.rows[0];
  const group = row?.access_group ? String(row.access_group) : null;
  if (!group) return null;
  const { loadAccess, userIdFromToken, isDeviceToken } = require("./teamAccess");
  const userId = req.access?.id || req.user?.id || userIdFromToken(req);
  if (!userId) return { group, label: groupLabel(group) };
  let access = req.access;
  if (!access) {
    try {
      access = await loadAccess(userId);
    } catch {
      access = null;
    }
    if (access && isDeviceToken(req)) access = null; // TV passes are viewers
  }
  const owner = row.created_by && String(row.created_by) === String(userId);
  return groupBlock({ group, userId, staff: isStaffAccess(access), ownerOrAdmin: owner });
}

function blockedBody(block) {
  return {
    message: `This video is for ${block.label}.`,
    requires_group: block.group,
    requires_group_label: block.label,
  };
}

module.exports = {
  configuredGroups,
  groupLabel,
  isKnownGroup,
  ensureSchema,
  userGroups,
  isStaffAccess,
  videoGroup,
  groupBlock,
  blockForRequest,
  blockedBody,
  KEY_RE,
};
