// server-api/lib/accountDeletion.js
//
// A member deletes their own account (Google Play's account-deletion rule,
// Dec 2026). Everything runs in ONE transaction: all of it or nothing.
//
// Who may self-delete: ordinary members only. Staff, admins and the Owner, and
// anyone who created content (videos, categories, live events, channels,
// resources), are refused with "contact the ministry". Deleting a user row
// cascades to videos/categories/live events they created, so this guard is
// what keeps a staff member's uploads safe.
//
// What happens to a member's data:
//   deleted     – their personal things (progress, lists, playlists, reminders,
//                 likes, comments, posts, chat, devices, notifications, …),
//                 then the user row (which cascades the rest: profile,
//                 devices, subscriptions, playlists, push tokens, …)
//   anonymised  – view/analytics rows keep counting, without the person
//                 (user_id set to NULL; deleted if the column can't be NULL)
// Tables or columns a ministry's database doesn't have are skipped.

const db = require("../db");

const DELETE_ROWS = [
  ["user_watchlist", "user_id"],
  ["watch_progress", "user_id"],
  ["live_reminders", "user_id"],
  ["live_registrations", "user_id"],
  ["live_attendance", "user_id"],
  ["live_chat_messages", "user_id"],
  ["site_live_chat", "user_id"],
  ["comment_likes", "user_id"],
  ["post_likes", "user_id"],
  ["comments", "user_id"],
  ["comments", "author_id"],
  ["posts", "author_id"],
  ["device_links", "user_id"],
  ["email_job_items", "user_id"],
  ["usage_events", "user_id"],
  ["usage_counters", "user_id"],
  ["subscription_addons", "user_id"],
  ["integrations", "user_id"],
];
const ANONYMISE = [
  ["video_views", "user_id"],
  ["analytics_events", "user_id"],
];
// Content that must not disappear with a person: if they created any of it,
// self-deletion is refused (the ministry handles it).
const CREATED_CONTENT = [
  ["videos", "created_by", "videos"],
  ["categories", "created_by", "categories"],
  ["live_events", "created_by", "live events"],
  ["channels", "owner_user_id", "channels"],
  ["channels", "owner_id", "channels"],
  ["channels", "user_id", "channels"],
  ["resources", "owner_user_id", "resources"],
];

async function columnsOf(client) {
  const r = await client.query(
    `SELECT table_name, column_name, is_nullable
       FROM information_schema.columns
      WHERE table_schema = 'public'`,
  );
  const m = new Map();
  for (const x of r.rows) m.set(`${x.table_name}.${x.column_name}`, x.is_nullable === "YES");
  return m;
}

/**
 * May this user delete their own account?
 * Returns { ok: true } or { ok: false, reason }.
 */
async function eligibility(userId, client = db) {
  const cols = await columnsOf(client);
  const u = await client.query(`SELECT * FROM users WHERE id = $1`, [userId]);
  const user = u.rows[0];
  if (!user) return { ok: false, reason: "Account not found." };
  const role = String(user.role || "user").toLowerCase();
  if (user.is_owner === true || role === "owner")
    return { ok: false, reason: "The Owner account can't be deleted here. Contact No Limits Media." };
  if (["admin", "staff", "superadmin", "super_admin", "creator"].includes(role))
    return { ok: false, reason: "Staff and admin accounts can't be deleted here. Contact the ministry." };
  if (cols.has("admin_team_roles.user_id")) {
    const t = await client.query(`SELECT 1 FROM admin_team_roles WHERE user_id::text = $1::text LIMIT 1`, [userId]);
    if (t.rowCount)
      return { ok: false, reason: "Team members can't delete their account here. Contact the ministry." };
  }
  for (const [table, col, label] of CREATED_CONTENT) {
    if (!cols.has(`${table}.${col}`)) continue;
    const r = await client.query(`SELECT 1 FROM ${table} WHERE ${col}::text = $1::text LIMIT 1`, [userId]);
    if (r.rowCount)
      return {
        ok: false,
        reason: `This account created ${label} on the site. Contact the ministry to delete it, so nothing is lost.`,
      };
  }
  return { ok: true };
}

/**
 * Delete a member's account and personal data. Returns { ok, summary } or
 * { ok: false, reason }.
 */
async function deleteAccount(userId) {
  const client = await db.pool.connect();
  try {
    await client.query("BEGIN");
    const ok = await eligibility(userId, client);
    if (!ok.ok) {
      await client.query("ROLLBACK");
      return ok;
    }
    const cols = await columnsOf(client);
    const summary = {};
    for (const [table, col] of DELETE_ROWS) {
      if (!cols.has(`${table}.${col}`)) continue;
      const r = await client.query(`DELETE FROM ${table} WHERE ${col}::text = $1::text`, [userId]);
      if (r.rowCount) summary[table] = (summary[table] || 0) + r.rowCount;
    }
    for (const [table, col] of ANONYMISE) {
      if (!cols.has(`${table}.${col}`)) continue;
      const nullable = cols.get(`${table}.${col}`);
      const r = nullable
        ? await client.query(`UPDATE ${table} SET ${col} = NULL WHERE ${col}::text = $1::text`, [userId])
        : await client.query(`DELETE FROM ${table} WHERE ${col}::text = $1::text`, [userId]);
      if (r.rowCount) summary[`${table} (${nullable ? "anonymised" : "deleted"})`] = r.rowCount;
    }
    const d = await client.query(`DELETE FROM users WHERE id = $1`, [userId]);
    if (!d.rowCount) {
      await client.query("ROLLBACK");
      return { ok: false, reason: "Account not found." };
    }
    await client.query("COMMIT");
    return { ok: true, summary };
  } catch (e) {
    try {
      await client.query("ROLLBACK");
    } catch {
      /* ignore */
    }
    throw e;
  } finally {
    client.release();
  }
}

module.exports = { eligibility, deleteAccount };
