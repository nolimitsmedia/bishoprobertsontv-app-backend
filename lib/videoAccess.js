// lib/videoAccess.js — what a viewer may see of a video.
//
// 1. publicVideo(row): the signed-out view. Removes everything that would let
//    someone play the FULL video without signing in: file and player
//    addresses, Bunny/Wasabi ids, import records. Thumbnails, titles and the
//    preview clip's own fields stay.
// 2. signBunnyEmbed(url) / embedForRow(row): Bunny Stream player links signed
//    with "Embed view token authentication" (Bunny › Stream › library ›
//    Security). Set BUNNY_STREAM_TOKEN_KEY on the server to the library's
//    "Token authentication key". Without it, links are returned unchanged, so
//    nothing breaks before the switch is turned on in Bunny.
const crypto = require("crypto");

const PRIVATE_FIELDS = [
  "video_url",
  "playback_url",
  "embed_url",
  "bunny_embed_url",
  "signed_embed_url",
  "hls_url",
  "bunny_video_id",
  "bunny_stream_id",
  "stream_video_id",
  "provider_key",
  "source_meta",
  "source_url",
  "original_url",
  "file_url",
  "storage_key",
  "wasabi_key",
  "wasabi_bucket",
  "wasabi_region",
  "wasabi_endpoint",
  "preview_video_url",
  "preview_embed_url",
  "preview_bunny_video_id",
];
const PRIVATE_META = [
  "bunny_stream_import",
  "bunny_stream_migration",
  "wasabi_import",
  "preview_clip",
  "embed_url",
  "bunny_embed_url",
  "bunny_video_id",
  "bunny_stream_id",
  "provider_key",
  "video_url",
  "playback_url",
  "hls_url",
  "source_url",
  "original_url",
];

function publicVideo(row) {
  if (!row || typeof row !== "object") return row;
  const out = { ...row };
  for (const k of PRIVATE_FIELDS) delete out[k];
  if (out.metadata && typeof out.metadata === "object") {
    const m = { ...out.metadata };
    for (const k of PRIVATE_META) delete m[k];
    out.metadata = m;
  }
  // Viewer group (e.g. Partners): say so, so pages can show the right message.
  if (out.access_group) {
    out.requires_group = String(out.access_group);
    out.requires_group_label = require("./accessGroups").groupLabel(out.requires_group);
  }
  return out;
}

const EMBED_RE = /^https:\/\/(?:iframe|player)\.mediadelivery\.net\/(?:embed|play)\/(\d+)\/([0-9a-f-]{20,40})/i;

function tokenKey() {
  return String(process.env.BUNNY_STREAM_TOKEN_KEY || process.env.BUNNY_EMBED_TOKEN_KEY || "").trim();
}

function ttlSeconds() {
  const n = Number(process.env.BUNNY_EMBED_TOKEN_TTL_SECONDS);
  return Number.isFinite(n) && n >= 300 ? Math.floor(n) : 6 * 3600;
}

// Adds token + expires to a Bunny Stream player link (Bunny's documented
// signing: SHA256_HEX(token_security_key + video_id + expiration)).
function signBunnyEmbed(url, ttl = ttlSeconds()) {
  const key = tokenKey();
  const s = String(url || "").trim();
  if (!key || !s) return s;
  const m = s.match(EMBED_RE);
  if (!m) return s;
  const videoId = m[2];
  const expires = Math.floor(Date.now() / 1000) + ttl;
  const token = crypto.createHash("sha256").update(`${key}${videoId}${expires}`).digest("hex");
  try {
    const u = new URL(s);
    u.searchParams.set("token", token);
    u.searchParams.set("expires", String(expires));
    return u.toString();
  } catch {
    return s;
  }
}

function bunnyIds(row) {
  const m = (row && row.metadata) || {};
  const lib =
    row?.bunny_library_id ||
    m.bunny_library_id ||
    m.bunny_stream_import?.bunny_library_id ||
    row?.source_meta?.bunny_library_id ||
    process.env.BUNNY_STREAM_LIBRARY_ID ||
    null;
  const vid =
    row?.bunny_video_id ||
    row?.bunny_stream_id ||
    m.bunny_video_id ||
    m.bunny_stream_import?.bunny_video_id ||
    null;
  return { lib, vid };
}

// The player link for a viewer who may watch the full video, signed when
// Bunny's embed protection is on. "" when the video isn't on Bunny Stream.
function embedForRow(row) {
  if (!row) return "";
  const m = row.metadata || {};
  const candidates = [row.embed_url, row.bunny_embed_url, m.embed_url, m.bunny_embed_url, row.video_url, row.playback_url];
  let url = candidates.map((x) => String(x || "").trim()).find((x) => EMBED_RE.test(x)) || "";
  if (!url) {
    const { lib, vid } = bunnyIds(row);
    if (lib && vid) url = `https://iframe.mediadelivery.net/embed/${lib}/${vid}`;
  }
  return url ? signBunnyEmbed(url) : "";
}

module.exports = {
  PRIVATE_FIELDS,
  PRIVATE_META,
  publicVideo,
  signBunnyEmbed,
  embedForRow,
  isBunnyEmbed: (u) => EMBED_RE.test(String(u || "")),
  embedSigningOn: () => !!tokenKey(),
};
