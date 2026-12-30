#!/usr/bin/env node
// server-api/scripts/remove-payment-wording.js
//
// For a ministry with NO payments (BishopRobertson.TV): takes the paid-membership,
// billing and Stripe wording out of its saved Terms and Privacy pages and puts the
// free-account wording in, exactly as a new no-payment ministry gets them.
//
// - Only blocks that still have the ORIGINAL starting wording are changed. Anything
//   the admin has already edited is left alone and listed, to fix by hand.
// - Dry run by default: shows what would change and changes nothing.
// - --apply: first saves a backup of both pages in the database
//   (site_design_settings › legal_pages_backup_<time>), then updates the draft and
//   published copies.
//
//   node scripts/remove-payment-wording.js            (look first)
//   node scripts/remove-payment-wording.js --apply    (change)
//
// It uses DATABASE_URL like the server does (from server-api/.env or the
// PowerShell window). It prints the database host before doing anything.

try {
  require("dotenv").config();
} catch {
  /* environment as is */
}

const APPLY = process.argv.includes("--apply");
const SLUGS = ["terms", "privacy"];

function loadPages(paymentsOn) {
  process.env.PAYMENTS = paymentsOn ? "true" : "false";
  const key = require.resolve("../lib/builtinPages");
  delete require.cache[key];
  return require("../lib/builtinPages").BUILTIN_PAGES;
}

// every text-carrying block, in order
function textBlocks(content) {
  const out = [];
  for (const sec of content?.extra_sections || []) {
    for (const b of sec.blocks || []) {
      if (typeof b.html === "string") out.push({ b, field: "html" });
      else if (typeof b.text === "string") out.push({ b, field: "text" });
    }
  }
  return out;
}


// Split HTML into paragraphs / list items / headings, with their positions.
function chunks(html) {
  const re = /<(h[1-6]|p|li)\b[^>]*>[\s\S]*?<\/\1>|<\/?(ul|ol)\b[^>]*>/g;
  const out = [];
  let m;
  while ((m = re.exec(String(html)))) out.push({ t: m[0], s: m.index, e: m.index + m[0].length });
  return out;
}

// Runs of chunks that differ between old and new html -> [{from, to}], each taken
// exactly as written (separators between paragraphs included). A pure insertion
// is anchored to the chunk before it.
function paragraphEdits(oldHtml, newHtml) {
  const A = chunks(oldHtml);
  const B = chunks(newHtml);
  const a = A.map((x) => x.t);
  const b = B.map((x) => x.t);
  const L = Array.from({ length: a.length + 1 }, () => new Array(b.length + 1).fill(0));
  for (let i = a.length - 1; i >= 0; i--)
    for (let j = b.length - 1; j >= 0; j--)
      L[i][j] = a[i] === b[j] ? L[i + 1][j + 1] + 1 : Math.max(L[i + 1][j], L[i][j + 1]);
  const out = [];
  let i = 0;
  let j = 0;
  while (i < a.length || j < b.length) {
    if (i < a.length && j < b.length && a[i] === b[j]) {
      i++;
      j++;
      continue;
    }
    const i0 = i;
    const j0 = j;
    while ((i < a.length || j < b.length) && !(i < a.length && j < b.length && a[i] === b[j])) {
      if (j >= b.length || (i < a.length && L[i + 1][j] >= L[i][j + 1])) i++;
      else j++;
    }
    const oldRun = i > i0 ? oldHtml.slice(A[i0].s, A[i - 1].e) : "";
    const newRun = j > j0 ? newHtml.slice(B[j0].s, B[j - 1].e) : "";
    if (oldRun) out.push({ from: oldRun, to: newRun });
    else if (i0 > 0) {
      // insertion after chunk i0-1: keep it, add the new run after it
      const anchor = A[i0 - 1].t;
      const sep = newHtml.slice(B[j0 - 1] ? B[j0 - 1].e : B[j0].s, B[j0].s);
      out.push({ from: anchor, to: anchor + sep + newRun });
    }
  }
  return out;
}

async function main() {
  const url = process.env.DATABASE_URL || "";
  if (!url) {
    console.error("DATABASE_URL is not set.");
    process.exit(1);
  }
  let host = "?";
  try {
    host = new URL(url).hostname;
  } catch {
    /* keep ? */
  }
  console.log(`Database: ${host}`);
  console.log(APPLY ? "Mode: APPLY (will change the pages)\n" : "Mode: dry run (nothing is changed)\n");

  const db = require("../db");
  const ministry = await require("../lib/siteIdentity").siteName();
  const fill = (str) => String(str).split("{{SITE_NAME}}").join(ministry);

  const withPay = loadPages(true);
  const noPay = loadPages(false);

  let changedAny = false;
  const backup = {};
  const updates = [];

  for (const slug of SLUGS) {
    const A = withPay.find((p) => p.slug === slug)?.content();
    const B = noPay.find((p) => p.slug === slug)?.content();
    if (!A || !B) continue;
    const ta = textBlocks(A);
    const tb = textBlocks(B);
    if (ta.length !== tb.length) {
      console.error(`${slug}: starting pages differ in shape; stopping.`);
      process.exit(1);
    }
    // Paragraph-level edits: in each block that differs, find the runs of
    // paragraphs / list items / headings that changed (old run -> new run).
    const edits = [];
    ta.forEach((x, i) => {
      const o = fill(x.b[x.field]);
      const n = fill(tb[i].b[tb[i].field]);
      if (o !== n) edits.push(...paragraphEdits(o, n));
    });

    const r = await db.query(
      `SELECT id, title, draft_json, published_json, content_json FROM pages WHERE slug = $1 LIMIT 1`,
      [slug],
    );
    const row = r.rows[0];
    if (!row) {
      console.log(`${slug}: no saved page (the site shows its built-in version).`);
      continue;
    }
    console.log(`${row.title} (/${slug})`);
    backup[slug] = { draft_json: row.draft_json, published_json: row.published_json, content_json: row.content_json };

    const short = (t) => t.replace(/<[^>]+>/g, " ").replace(/\s+/g, " ").trim().slice(0, 100);
    for (const e of edits)
      console.log(
        e.to
          ? `  • "${short(e.from)}…"\n      → "${short(e.to)}…"`
          : `  • remove "${short(e.from)}…"`,
      );

    const cols = {};
    for (const col of ["draft_json", "published_json", "content_json"]) {
      let v = row[col];
      if (!v) continue;
      if (typeof v === "string") {
        try {
          v = JSON.parse(v);
        } catch {
          continue;
        }
      }
      const done = new Set();
      for (const x of textBlocks(v)) {
        let cur = x.b[x.field];
        edits.forEach((e, k) => {
          if (cur.includes(e.from)) {
            cur = cur.split(e.from).join(e.to);
            done.add(k);
          }
        });
        x.b[x.field] = cur;
      }
      const label = { draft_json: "draft", published_json: "published (what visitors see)", content_json: "older copy" }[col];
      const missing = edits.filter((_, k) => !done.has(k));
      if (done.size) cols[col] = { value: v, n: done.size };
      console.log(
        `  ${label}: ${done.size}/${edits.length} changes` +
          (missing.length
            ? ` — not found as originally written (edited?), fix by hand in Admin › Pages: ${missing.map((m) => `"${short(m.from).slice(0, 60)}…"`).join("; ")}`
            : ""),
      );
    }
    if (Object.keys(cols).length) {
      changedAny = true;
      updates.push({ id: row.id, slug, cols });
    } else {
      console.log("  nothing to change on this page.");
    }
    console.log("");
  }

  if (!changedAny) {
    console.log("Nothing to change.");
    process.exit(0);
  }
  if (!APPLY) {
    console.log("Dry run only. To make these changes: node scripts/remove-payment-wording.js --apply");
    process.exit(0);
  }

  const stamp = new Date().toISOString().replace(/[:.]/g, "-");
  await db.query(`CREATE TABLE IF NOT EXISTS site_design_settings (
    setting_key text PRIMARY KEY, draft_json jsonb, published_json jsonb, updated_at timestamptz DEFAULT now())`);
  await db.query(
    `INSERT INTO site_design_settings (setting_key, published_json, updated_at) VALUES ($1, $2::jsonb, now())`,
    [`legal_pages_backup_${stamp}`, JSON.stringify(backup)],
  );
  console.log(`Backup saved: site_design_settings › legal_pages_backup_${stamp}`);
  for (const u of updates) {
    const sets = [];
    const vals = [u.id];
    for (const [col, x] of Object.entries(u.cols)) {
      vals.push(JSON.stringify(x.value));
      sets.push(`${col} = $${vals.length}::jsonb`);
    }
    await db.query(`UPDATE pages SET ${sets.join(", ")}, updated_at = NOW() WHERE id = $1`, vals);
    console.log(`Updated /${u.slug}`);
  }
  console.log("\nDone. Open the site's Terms and Privacy pages to check.");
  process.exit(0);
}

main().catch((e) => {
  console.error("Failed:", e.message);
  process.exit(1);
});
