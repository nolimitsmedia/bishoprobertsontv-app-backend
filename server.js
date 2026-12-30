// server-api/server.js
require("dotenv").config();

// Every ministry's server needs its own JWT_SECRET: some code falls back to a
// well-known development value without it, which would let anyone forge a
// sign-in. Refuse to start in production rather than run unsafely.
{
  const secret = process.env.JWT_SECRET || "";
  const production =
    process.env.NODE_ENV === "production" || !!process.env.RENDER;
  if (!secret && production) {
    console.error(
      "[boot] JWT_SECRET is not set. Add a long random value in the server's environment settings (e.g. node -e \"console.log(require('crypto').randomBytes(48).toString('hex'))\") and restart.",
    );
    process.exit(1);
  }
  if (secret && secret.length < 32)
    console.warn(
      "[boot] JWT_SECRET is short; use at least 32 random characters.",
    );
}
console.log("[boot] server.js path:", __filename);
const express = require("express");
const cors = require("cors");
const path = require("path");
const http = require("http");
const { Server } = require("socket.io");

// Detect Local Mode
const IS_LOCAL = process.env.LOCAL_DEV === "true";

console.log(`[server] Local dev mode: ${IS_LOCAL}`);

// DB - always load (safe)
const db = require("./db");

// Firebase (conditionally loaded)
let sendPushNotification = () => {};
if (!IS_LOCAL) {
  try {
    ({ sendPushNotification } = require("./notifications/firebase"));
  } catch (e) {
    console.error("[firebase] Failed to load:", e.message);
  }
} else {
  console.log("[local-dev] Firebase disabled");
}

// Routers
const authRoutes = require("./routes/auth");
const videosRoutes = require("./routes/videos");
const categoriesRoutes = require("./routes/categories");
const subscriptionRoutes = require("./routes/subscription");
const collectionsRoutes = require("./routes/collections");
const liveRoutes = require("./routes/live");
const streamcontrolRoutes = require("./routes/streamcontrol");
const siteRoutes = require("./routes/site");
const pricingRoutes = require("./routes/pricing");
const checkoutRoutes = require("./routes/checkout");
const demoRoutes = require("./routes/demo");

const uploadsRouter = require("./routes/upload");
const accountRoutes = require("./routes/account");
const resourcesRoutes = require("./routes/resources");

const adminDashboardRoutes = require("./routes/adminDashboard");
const adminCalendarRoutes = require("./routes/adminCalendar");
const adminResourcesRoutes = require("./routes/adminResources");
const adminOrganizeRoutes = require("./routes/adminOrganize");

const facebookRoutes = require("./routes/facebook");
const integrationsRoutes = require("./routes/integrations");
const bunnyDirectRoutes = require("./routes/bunnyDirect");

// ✅ TUS (optional) – if file doesn't exist yet, don’t crash the server
let tusRouter = null;
try {
  tusRouter = require("./routes/tus");
} catch (e) {
  tusRouter = null;
  console.log("[tus] tus router not found (skipping):", e.message);
}

// Conditional routes
let usageRoutes = null;
let analyticsRoutes = null;

// Usage can remain prod-only if you want
if (!IS_LOCAL) {
  usageRoutes = require("./routes/usage");
} else {
  console.log("[local-dev] usage disabled");
}

// ✅ Analytics should work in local too (needed for Admin Analytics page)
analyticsRoutes = require("./routes/analytics");

const publicRoutes = require("./routes/public");
const devicesRoutes = require("./routes/devices");
const devEmailRoutes = require("./routes/dev-email");
const emailsRoutes = require("./routes/emails");
const channelsRouter = require("./routes/channels");
const playlistsRouter = require("./routes/playlists");
const communityRoutes = require("./routes/community");
// const authBridge = require("./middleware/auth-bridge");
const authenticateAdmin = require("./middleware/authenticateAdmin");
// Phase 8-1: team roles (Website Manager, Content Manager).
const { requireArea, attachTeamAccess } = require("./lib/teamAccess");
const contentStaff = requireArea("content");
const authBridge = require("./middleware/auth-bridge");
const bunnyStreamRouter = require("./routes/bunnyStream");
// Legacy pages router disabled: overlapping unguarded endpoints.
const adminAnalyticsRoutes = require("./routes/adminAnalytics");
const adminUsersRoutes = require("./routes/adminUsers");
const adminWasabiImport = require("./routes/adminWasabiImport");
const adminWasabi = require("./routes/adminWasabi");

const {
  stripeWebhookHandler,
  paypalWebhookHandler,
} = require("./routes/webhooks");

const app = express();

// ✅ Avoid favicon hitting your 404 handler
app.get("/favicon.ico", (_req, res) => res.status(204).end());

const server = http.createServer(app);

/* --------------------------------------------------------
   CORS — GitHub Pages + Render + Localhost
   FIXES:
   - Allow x-access-token (and other custom headers)
   - Proper OPTIONS handling without path-to-regexp crashes
--------------------------------------------------------- */

const baseOrigins = (
  process.env.CLIENT_ORIGIN ||
  "http://localhost:5001,https://nolimitsmedia.github.io"
)
  .split(",")
  .map((s) => s.trim())
  .filter(Boolean);

const extraOrigins = [
  process.env.PUBLIC_URL,
  process.env.PUBLIC_BASE_URL,
  process.env.API_BASE,
  process.env.REACT_APP_API_BASE,
  "https://bishoprobertsontv-app.onrender.com",
].filter(Boolean);

// Normalize (remove trailing slash)
const configuredOrigins = Array.from(
  new Set(
    [...baseOrigins, ...extraOrigins].map((o) => String(o).replace(/\/$/, "")),
  ),
);

function isAllowedOrigin(origin) {
  if (!origin) return true; // allow curl/postman/no-origin
  const o = String(origin).replace(/\/$/, "");
  if (configuredOrigins.includes(o)) return true;
  if (/^https?:\/\/localhost(:\d+)?$/.test(o)) return true;
  return false;
}

console.log(`[server] CORS allowed origins: ${configuredOrigins.join(", ")}`);

const corsOptions = {
  origin: (origin, cb) => {
    const ok = isAllowedOrigin(origin);
    if (!ok) {
      console.log(`[CORS BLOCKED] origin=${origin}`);
      // IMPORTANT: return false (don’t throw), so browser gets a clean response
      return cb(null, false);
    }
    return cb(null, true);
  },
  credentials: true,
  methods: ["GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS"],

  // ✅ MUST include x-access-token (your login preflight was blocked)
  allowedHeaders: [
    "Content-Type",
    "Authorization",
    "x-access-token",
    "x-direct-upload-token",
    "x-upload-token",
    "X-Requested-With",
    "Cache-Control",
    "Pragma",
  ],

  // Some clients send this; harmless to allow
  exposedHeaders: ["Content-Length", "Content-Range", "Content-Disposition"],

  optionsSuccessStatus: 204,
};

app.set("trust proxy", 1);

// ✅ Apply CORS once
app.use(cors(corsOptions));

// ✅ Preflight for any route (NO app.options("*") to avoid path-to-regexp issues)
app.use((req, res, next) => {
  if (req.method === "OPTIONS") {
    // Ensure CORS headers are present
    return cors(corsOptions)(req, res, () => res.sendStatus(204));
  }
  next();
});

/* --------------------------------------------------------
   SOCKET.IO CORS
--------------------------------------------------------- */

const io = new Server(server, {
  cors: {
    origin: (origin, cb) =>
      isAllowedOrigin(origin) ? cb(null, true) : cb(new Error("Not allowed")),
    methods: ["GET", "POST", "PUT", "PATCH", "DELETE"],
    credentials: true,
  },
});

app.set("io", io);

/* --------------------------------------------------------
   STRIPE WEBHOOK (RAW)
--------------------------------------------------------- */
app.post(
  "/api/webhooks/stripe",
  express.raw({ type: "application/json" }),
  (req, res) => {
    req.rawBody = req.body;
    return stripeWebhookHandler(req, res);
  },
);

/* --------------------------------------------------------
   BODY PARSERS
--------------------------------------------------------- */
app.use(express.json({ limit: "5mb" }));
app.use(express.urlencoded({ extended: true }));

/**
 * authBridge runs globally (keeps legacy behavior)
 */

app.use(authBridge);

app.use((req, _res, next) => {
  req.db = db;
  next();
});

/* --------------------------------------------------------
   STATIC UPLOADS
--------------------------------------------------------- */
app.use(
  "/uploads",
  express.static(path.join(__dirname, "uploads"), {
    setHeaders: (res) => {
      res.setHeader(
        "Cache-Control",
        "public, max-age=600, stale-while-revalidate=600",
      );
    },
  }),
);

/* --------------------------------------------------------
   FACEBOOK AUTH (Fixes your 404 status)
--------------------------------------------------------- */

app.get("/api/auth/facebook/status", (_req, res) => {
  res.json({ ok: true, connected: false });
});

app.use("/api/auth/facebook", facebookRoutes);

/* --------------------------------------------------------
   ROUTES
--------------------------------------------------------- */

app.use("/api/auth", authRoutes);

app.use("/api/videos", require("./routes/videoPlaybackUrl"));
app.use("/api/videos", attachTeamAccess, videosRoutes);
app.use("/api/categories", attachTeamAccess, categoriesRoutes);

// ✅ uploads (no limit on multipart sizes; multer config controls max bytes)
app.use("/api/uploads", uploadsRouter);
app.use("/api/upload", uploadsRouter);

// ✅ Page-builder uploads (/api/uploads/pages)
// Use Bunny Storage when enabled; otherwise fall back to local /uploads/pages.
if (String(process.env.USE_BUNNY_STORAGE || "").toLowerCase() === "true") {
  app.use("/api/uploads", require("./routes/uploadsPagesBunny"));
} else {
  app.use("/api/uploads", require("./routes/uploadsPages"));
}

app.use("/api/subscription", subscriptionRoutes);
app.use("/api/collections", attachTeamAccess, collectionsRoutes);
// Series / program pages (admin collections shown as a series)
app.use("/api/series", attachTeamAccess, require("./routes/series"));
// Viewer groups (Partners): list groups, manage members (Users area)
app.use("/api/access-groups", require("./routes/accessGroups"));
// Members delete their own account (Google Play rule)
app.use("/api/account-deletion", require("./routes/accountDeletion"));

app.use("/api/live", attachTeamAccess, liveRoutes);
// attachTeamAccess: only staff with the Content area see the stream key.
app.use("/api/streamcontrol", attachTeamAccess, streamcontrolRoutes); // keep clean single mount

app.use("/api/site", siteRoutes);

app.use("/api", pricingRoutes);
app.use("/api", checkoutRoutes);
app.use("/api/demo", demoRoutes);

app.use("/api/uploads/bunny", bunnyDirectRoutes);

// ✅ usage stays prod-only
if (!IS_LOCAL && usageRoutes) {
  app.use("/api/usage", usageRoutes);
}

// ✅ analytics always enabled (fixes 404 in local)
app.use("/api/analytics", analyticsRoutes);

app.use("/api", accountRoutes);
app.use("/api/resources", resourcesRoutes);

// public misc routes
app.use("/api/public", publicRoutes);

app.use("/api/devices", devicesRoutes);

// Security: the test-email route is for local development only, and admin only.
if (process.env.NODE_ENV !== "production") {
  app.use("/dev", authenticateAdmin, devEmailRoutes);
}
app.use("/api/emails", emailsRoutes);
app.use("/api/admin/email/automations", require("./routes/emailAutomations"));
app.use("/api/admin/email", require("./routes/adminEmail"));
app.use("/api/email-preferences", require("./routes/emailPreferences"));

app.use("/api", bunnyStreamRouter);

app.use("/api/channels", channelsRouter);

app.use("/api/pages", require("./routes/pagesPublic"));
app.use("/api/admin/pages", require("./routes/adminPages"));
// once: Contact, Terms and Privacy become editable pages in Admin › Pages.
// Never stops the server: a missing / older routes/adminPages.js only warns.
try {
  const { seedBuiltinPages } = require("./routes/adminPages");
  if (typeof seedBuiltinPages === "function") {
    seedBuiltinPages()
      .then(
        (r) =>
          r?.added?.length &&
          console.log("[pages] added editable pages:", r.added.join(", ")),
      )
      .catch((e) =>
        console.warn("[pages] could not add the built-in pages:", e.message),
      );
  } else {
    console.warn(
      "[pages] routes/adminPages.js is an older copy — copy the new one to add Contact / Terms / Privacy to Pages.",
    );
  }
} catch (e) {
  console.warn("[pages] could not add the built-in pages:", e.message);
}
// Phase 7-2: publish scheduled pages: shortly after start-up, then every minute.
{
  const { runDueSchedules } = require("./routes/adminPages");
  const first = setTimeout(() => runDueSchedules(), 15 * 1000);
  const every = setInterval(() => runDueSchedules(), 60 * 1000);
  first.unref?.();
  every.unref?.();
}
// Phase 4G-C3: reusable section library (admin only).
app.use("/api/admin/sections", require("./routes/adminSections"));
// Phase 4H-1: media library (admin only).
app.use("/api/admin/media", require("./routes/adminMedia"));
// Phase 8-1: access check for the admin panel, and team management.
app.use("/api/admin/access", require("./routes/adminAccess"));
app.use("/api/admin/team", require("./routes/adminTeam"));
// Site options: homepage choice and site-wide custom CSS.
app.use("/api/site-options", require("./routes/siteOptions"));
// Release 1.2: Form element submissions (public submit + admin inbox).
app.use("/api/forms", require("./routes/forms"));
// Release 2.0: viewer experience (Browse rows, Continue Watching, My List).
app.use("/api/viewer", require("./routes/viewer"));
// Release 2.2: live streaming integration (any provider) and unified live status.
{
  const live = require("./routes/liveIntegration");
  app.use("/api/live-status", live.publicRouter);
  app.use("/api/live-settings", live.adminRouter);
}
// Release 2.2 Part B: live page chat and "Notify me" reminders.
{
  const chat = require("./routes/liveChat");
  app.use("/api/live-chat", chat.router);
  const reminders = require("./routes/liveReminders");
  app.use("/api/live-reminders", reminders.router);
  reminders.startReminderWorker();
  // Package B: welcome follow-up, new sermon alerts, weekly roundup,
  // continue watching, we miss you (each switched on in Email Automations).
  try {
    require("./services/emailAutomationWorker").startEmailAutomationWorker();
  } catch (e) {
    console.warn("[emailAutomations] not started:", e?.message || e);
  }
}
// Release 2.3 Part B: real preview clips (Content › Preview Clips).
app.use("/api/admin/preview-clips", require("./routes/previewClips"));
// Video durations from Bunny (Videos › More actions › Sync durations; automatic every 30 min)
app.use("/api/admin/videos/durations", require("./routes/durationSync"));
require("./services/durationSync").startAuto();
require("./services/previewClips").startAutoWorker();
// Customer-editable public header navigation (separate from CMS pages).
app.use("/api/navigation", require("./routes/navigation"));
app.use("/api/site-design", require("./routes/siteDesign"));

// ✅ playlists router (admin + public endpoints live here)
app.use("/api/playlists", playlistsRouter);

// ✅ community
app.use("/api/community", attachTeamAccess, communityRoutes);

// ✅ admin routes
app.use("/api/admin/dashboard", adminDashboardRoutes);
// Security: reading events stays public (Home and Live pages use it);
// creating, changing and deleting require an admin.
app.use(
  "/api/admin/calendar",
  (req, res, next) =>
    ["GET", "HEAD", "OPTIONS"].includes(req.method)
      ? next()
      : contentStaff(req, res, next),
  adminCalendarRoutes,
);
app.use("/api/admin/resources", contentStaff, adminResourcesRoutes); // admin or Content Manager
app.use("/api/admin/organize", contentStaff, adminOrganizeRoutes); // admin or Content Manager
app.use("/api/integrations", integrationsRoutes);
// Legacy pages router disabled; use authenticated adminPages and pagesPublic.
app.use("/api/admin/analytics", adminAnalyticsRoutes);
app.use("/api/admin/users", adminUsersRoutes);
app.use("/api/admin/wasabi", contentStaff, require("./routes/wasabiImport")); // admin or Content Manager
// app.use("/api/storage", require("./routes/storage"));
app.use("/api/admin/storage", require("./routes/storage"));
// The old job-based importer (/api/admin/import-jobs) was retired; Cloud Storage replaces it.
// Cloud Storage: connect any cloud storage + the customer's own Bunny Stream library
app.use(
  "/api/admin/cloud-storage",
  requireArea("website", "content"),
  require("./routes/cloudStorage"),
);
// a Bunny Stream library saved on the Cloud Storage page replaces the env settings
require("./lib/bunnyConfig").load();
// app.use("/api/admin/wasabi", adminWasabiImport);
// app.use("/api/admin/wasabi", adminWasabi);

/**
 * ✅ Compatibility alias for Catalog.js:
 * Frontend calls:  /api/public/collections?limit=1000
 * We forward it to: /api/playlists/public?limit=1000
 */
app.use("/api/public/collections", (req, res, next) => {
  req.url = "/public" + (req.url || "");
  return playlistsRouter(req, res, next);
});

/* --------------------------------------------------------
   HEALTH
--------------------------------------------------------- */
app.get("/", (_req, res) => res.send("API running"));
app.get("/api/health", (_req, res) => res.json({ ok: true }));

/* --------------------------------------------------------
   DEVICE ROUTES
--------------------------------------------------------- */
app.use("/play", require("./routes/playback"));
app.use("/watch", require("./routes/watch"));
app.use("/devices", require("./routes/devices"));
app.use("/me", require("./routes/library"));

app.use("/api/comments", attachTeamAccess, require("./routes/comments"));
app.use("/api/notifications", require("./routes/notifications"));
app.use("/api/push", require("./routes/push"));

// ✅ TUS endpoint (only mounts if ./routes/tus exists)
if (tusRouter) {
  // Not used by the admin panel (uploads go straight to Bunny). Staff only,
  // so strangers can't fill the server's disk.
  app.use("/api/uploads/tus", requireArea("content"), tusRouter);
}

/* --------------------------------------------------------
   SOCKET.IO CHAT
--------------------------------------------------------- */
require("./routes/liveChat").attach(io); // Release 2.2: secured live page chat

// Release 2.3: event-page chat moved to routes/liveChat.js (secured: names from
// accounts, "(guest)" for guests, limits, staff moderation).
require("./routes/liveChat").attachEventChat(io);

/* --------------------------------------------------------
   ERRORS
--------------------------------------------------------- */

app.use("/api", (req, res) => {
  res.status(404).json({ ok: false, error: "Not found" });
});

app.use((err, req, res, next) => {
  console.error("Unhandled error:", err);
  res.status(500).json({ ok: false, error: "Server error" });
});

// ✅ Email worker
try {
  const { startEmailWorker } = require("./workers/emailWorker");
  startEmailWorker(db, {
    intervalMs: 2500,
    batchSize: 25,
  });
} catch (e) {
  console.log("[emailWorker] not started:", e.message);
}

/* --------------------------------------------------------
   START
--------------------------------------------------------- */
const PORT = process.env.PORT || 5000;
const HOST = process.env.HOST || "0.0.0.0";

// Keep long-running Wasabi/Bunny imports alive.
server.requestTimeout = 0;
server.timeout = 0;
server.keepAliveTimeout = 75 * 1000;
server.headersTimeout = 76 * 1000;

server.listen(PORT, HOST, () => {
  console.log(`Server running on http://${HOST}:${PORT}`);
});
