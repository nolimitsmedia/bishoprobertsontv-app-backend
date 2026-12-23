-- Database structure only (no data). Generated 2026-12-23T01:13:33.383Z

CREATE EXTENSION IF NOT EXISTS "pg_trgm";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";
CREATE SEQUENCE IF NOT EXISTS "analytics_events_id_seq";
CREATE SEQUENCE IF NOT EXISTS "calendar_event_exceptions_id_seq";
CREATE SEQUENCE IF NOT EXISTS "calendar_event_series_id_seq";
CREATE SEQUENCE IF NOT EXISTS "calendar_events_id_seq";
CREATE SEQUENCE IF NOT EXISTS "calendar_series_exceptions_id_seq";
CREATE SEQUENCE IF NOT EXISTS "calendar_series_id_seq";
CREATE SEQUENCE IF NOT EXISTS "categories_id_seq";
CREATE SEQUENCE IF NOT EXISTS "channel_pages_id_seq";
CREATE SEQUENCE IF NOT EXISTS "channels_id_seq";
CREATE SEQUENCE IF NOT EXISTS "cloud_imports_id_seq";
CREATE SEQUENCE IF NOT EXISTS "cloud_storage_connections_id_seq";
CREATE SEQUENCE IF NOT EXISTS "cms_media_id_seq";
CREATE SEQUENCE IF NOT EXISTS "cms_page_revisions_id_seq";
CREATE SEQUENCE IF NOT EXISTS "cms_reusable_sections_id_seq";
CREATE SEQUENCE IF NOT EXISTS "collections_id_seq";
CREATE SEQUENCE IF NOT EXISTS "community_channels_id_seq";
CREATE SEQUENCE IF NOT EXISTS "community_comments_id_seq";
CREATE SEQUENCE IF NOT EXISTS "community_posts_id_seq";
CREATE SEQUENCE IF NOT EXISTS "demo_requests_id_seq";
CREATE SEQUENCE IF NOT EXISTS "device_activation_codes_id_seq";
CREATE SEQUENCE IF NOT EXISTS "device_activations_id_seq";
CREATE SEQUENCE IF NOT EXISTS "device_links_id_seq";
CREATE SEQUENCE IF NOT EXISTS "devices_id_seq";
CREATE SEQUENCE IF NOT EXISTS "email_connections_id_seq";
CREATE SEQUENCE IF NOT EXISTS "email_job_items_id_seq";
CREATE SEQUENCE IF NOT EXISTS "email_jobs_id_seq";
CREATE SEQUENCE IF NOT EXISTS "email_send_log_id_seq";
CREATE SEQUENCE IF NOT EXISTS "facebook_connections_id_seq";
CREATE SEQUENCE IF NOT EXISTS "form_submissions_id_seq";
CREATE SEQUENCE IF NOT EXISTS "import_job_items_id_seq";
CREATE SEQUENCE IF NOT EXISTS "import_jobs_id_seq";
CREATE SEQUENCE IF NOT EXISTS "integration_tokens_id_seq";
CREATE SEQUENCE IF NOT EXISTS "integrations_id_seq";
CREATE SEQUENCE IF NOT EXISTS "live_attendance_id_seq";
CREATE SEQUENCE IF NOT EXISTS "live_chat_messages_id_seq";
CREATE SEQUENCE IF NOT EXISTS "live_events_id_seq";
CREATE SEQUENCE IF NOT EXISTS "live_registrations_id_seq";
CREATE SEQUENCE IF NOT EXISTS "live_reminders_id_seq";
CREATE SEQUENCE IF NOT EXISTS "notifications_id_seq";
CREATE SEQUENCE IF NOT EXISTS "oauth_states_id_seq";
CREATE SEQUENCE IF NOT EXISTS "pages_id_seq";
CREATE SEQUENCE IF NOT EXISTS "plans_id_seq";
CREATE SEQUENCE IF NOT EXISTS "playlists_id_seq";
CREATE SEQUENCE IF NOT EXISTS "resources_id_seq";
CREATE SEQUENCE IF NOT EXISTS "site_live_chat_id_seq";
CREATE SEQUENCE IF NOT EXISTS "site_nav_id_seq";
CREATE SEQUENCE IF NOT EXISTS "site_pages_id_seq";
CREATE SEQUENCE IF NOT EXISTS "site_settings_id_seq";
CREATE SEQUENCE IF NOT EXISTS "storage_connections_id_seq";
CREATE SEQUENCE IF NOT EXISTS "subscription_addons_id_seq";
CREATE SEQUENCE IF NOT EXISTS "subscription_plans_id_seq";
CREATE SEQUENCE IF NOT EXISTS "subscriptions_id_seq";
CREATE SEQUENCE IF NOT EXISTS "usage_counters_id_seq";
CREATE SEQUENCE IF NOT EXISTS "usage_events_id_seq";
CREATE SEQUENCE IF NOT EXISTS "user_devices_id_seq";
CREATE SEQUENCE IF NOT EXISTS "user_playlists_id_seq";
CREATE SEQUENCE IF NOT EXISTS "user_push_tokens_id_seq";
CREATE SEQUENCE IF NOT EXISTS "user_watchlist_id_seq";
CREATE SEQUENCE IF NOT EXISTS "users_id_seq";
CREATE SEQUENCE IF NOT EXISTS "video_views_id_seq";
CREATE SEQUENCE IF NOT EXISTS "videos_id_seq";
CREATE SEQUENCE IF NOT EXISTS "wasabi_object_index_id_seq";
CREATE SEQUENCE IF NOT EXISTS "watch_progress_id_seq";

CREATE TABLE IF NOT EXISTS "admin_team_roles" (
  "user_id" integer NOT NULL,
  "role" text NOT NULL,
  "granted_by" integer,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE IF NOT EXISTS "analytics_events" (
  "id" bigint DEFAULT nextval('analytics_events_id_seq'::regclass) NOT NULL,
  "user_id" integer,
  "anon_id" text,
  "type" text NOT NULL,
  "video_id" integer,
  "position_sec" real,
  "duration_sec" real,
  "page" text,
  "meta" jsonb,
  "occurred_at" timestamp without time zone DEFAULT now(),
  "event_type" text
);
CREATE TABLE IF NOT EXISTS "calendar_event_exceptions" (
  "id" integer DEFAULT nextval('calendar_event_exceptions_id_seq'::regclass) NOT NULL,
  "series_id" integer NOT NULL,
  "occurrence_start_at" timestamp with time zone NOT NULL,
  "kind" text NOT NULL,
  "title" text,
  "type" text,
  "start_at" timestamp with time zone,
  "end_at" timestamp with time zone,
  "video_id" integer,
  "category_id" integer,
  "notes" text,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE IF NOT EXISTS "calendar_event_series" (
  "id" integer DEFAULT nextval('calendar_event_series_id_seq'::regclass) NOT NULL,
  "title" text NOT NULL,
  "type" text DEFAULT 'live'::text NOT NULL,
  "start_at" timestamp with time zone NOT NULL,
  "end_at" timestamp with time zone,
  "video_id" integer,
  "category_id" integer,
  "notes" text DEFAULT ''::text NOT NULL,
  "freq" text DEFAULT 'weekly'::text NOT NULL,
  "interval" integer DEFAULT 1 NOT NULL,
  "until_at" timestamp with time zone,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE IF NOT EXISTS "calendar_events" (
  "id" integer DEFAULT nextval('calendar_events_id_seq'::regclass) NOT NULL,
  "title" text NOT NULL,
  "type" text DEFAULT 'live'::text NOT NULL,
  "start_at" timestamp with time zone NOT NULL,
  "end_at" timestamp with time zone,
  "video_id" integer,
  "category_id" integer,
  "notes" text,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE IF NOT EXISTS "calendar_series" (
  "id" integer DEFAULT nextval('calendar_series_id_seq'::regclass) NOT NULL,
  "title" text NOT NULL,
  "type" text DEFAULT 'live'::text NOT NULL,
  "start_at" timestamp with time zone NOT NULL,
  "end_at" timestamp with time zone,
  "video_id" integer,
  "category_id" integer,
  "notes" text DEFAULT ''::text,
  "recurrence_json" jsonb DEFAULT '{}'::jsonb NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE IF NOT EXISTS "calendar_series_exceptions" (
  "id" integer DEFAULT nextval('calendar_series_exceptions_id_seq'::regclass) NOT NULL,
  "series_id" integer NOT NULL,
  "date" date NOT NULL,
  "action" text NOT NULL,
  "override_json" jsonb,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE IF NOT EXISTS "categories" (
  "id" integer DEFAULT nextval('categories_id_seq'::regclass) NOT NULL,
  "name" character varying(100) NOT NULL,
  "type" character varying(50),
  "description" text,
  "created_at" timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
  "slug" text,
  "created_by" integer,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL,
  "thumbnail_url" text
);
CREATE TABLE IF NOT EXISTS "channel_pages" (
  "id" integer DEFAULT nextval('channel_pages_id_seq'::regclass) NOT NULL,
  "channel_id" integer NOT NULL,
  "slug" text NOT NULL,
  "title" text NOT NULL,
  "kind" text DEFAULT 'custom'::text NOT NULL,
  "blocks" jsonb DEFAULT '[]'::jsonb NOT NULL,
  "seo" jsonb DEFAULT '{}'::jsonb NOT NULL,
  "nav_order" integer DEFAULT 0 NOT NULL,
  "is_visible" boolean DEFAULT true NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "page_slug" text NOT NULL,
  "is_home" boolean DEFAULT false NOT NULL,
  "sort_order" integer DEFAULT 0 NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL,
  "is_published" boolean DEFAULT false,
  "published_html" text,
  "content_draft" jsonb,
  "content_published" jsonb,
  "meta" jsonb DEFAULT '{}'::jsonb NOT NULL,
  "published_at" timestamp with time zone
);
CREATE TABLE IF NOT EXISTS "channels" (
  "id" integer DEFAULT nextval('channels_id_seq'::regclass) NOT NULL,
  "owner_user_id" integer NOT NULL,
  "slug" text NOT NULL,
  "title" text NOT NULL,
  "subtitle" text,
  "theme" jsonb DEFAULT '{}'::jsonb,
  "visibility" text DEFAULT 'public'::text NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "about" text,
  "theme_color" text,
  "text_color" text,
  "hero_image_url" text,
  "avatar_url" text,
  "website" text,
  "youtube" text,
  "facebook" text,
  "twitter" text,
  "instagram" text,
  "tiktok" text,
  "owner_id" integer,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL,
  "user_id" uuid,
  "hero_url" text,
  "social" jsonb DEFAULT '{}'::jsonb
);
CREATE TABLE IF NOT EXISTS "cloud_imports" (
  "id" integer DEFAULT nextval('cloud_imports_id_seq'::regclass) NOT NULL,
  "connection_id" integer,
  "provider" text,
  "key" text NOT NULL,
  "video_id" integer,
  "bunny_video_id" text,
  "mode" text DEFAULT 'new'::text,
  "status" text DEFAULT 'fetching'::text,
  "error" text,
  "created_by" integer,
  "created_at" timestamp with time zone DEFAULT now(),
  "updated_at" timestamp with time zone DEFAULT now()
);
CREATE TABLE IF NOT EXISTS "cloud_storage_connections" (
  "id" integer DEFAULT nextval('cloud_storage_connections_id_seq'::regclass) NOT NULL,
  "provider" text NOT NULL,
  "name" text,
  "public_json" jsonb DEFAULT '{}'::jsonb,
  "sealed" text,
  "status" text DEFAULT 'connected'::text,
  "last_error" text,
  "last_tested_at" timestamp with time zone,
  "created_at" timestamp with time zone DEFAULT now(),
  "updated_at" timestamp with time zone DEFAULT now()
);
CREATE TABLE IF NOT EXISTS "cms_media" (
  "id" bigint DEFAULT nextval('cms_media_id_seq'::regclass) NOT NULL,
  "url" text NOT NULL,
  "storage_key" text,
  "filename" text,
  "mime_type" text,
  "size_bytes" bigint,
  "width" integer,
  "height" integer,
  "title" text DEFAULT ''::text NOT NULL,
  "alt_text" text DEFAULT ''::text NOT NULL,
  "caption" text DEFAULT ''::text NOT NULL,
  "description" text DEFAULT ''::text NOT NULL,
  "source" text DEFAULT 'upload'::text NOT NULL,
  "created_by" integer,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE IF NOT EXISTS "cms_page_revisions" (
  "id" bigint DEFAULT nextval('cms_page_revisions_id_seq'::regclass) NOT NULL,
  "page_id" bigint NOT NULL,
  "kind" text NOT NULL,
  "title" text,
  "excerpt" text,
  "hero_image_url" text,
  "content_html" text,
  "content_json" jsonb,
  "seo" jsonb,
  "content_hash" text NOT NULL,
  "created_by" integer,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE IF NOT EXISTS "cms_reusable_sections" (
  "id" bigint DEFAULT nextval('cms_reusable_sections_id_seq'::regclass) NOT NULL,
  "name" text NOT NULL,
  "category" text,
  "section_json" jsonb NOT NULL,
  "created_by" integer,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE IF NOT EXISTS "collection_videos" (
  "collection_id" integer NOT NULL,
  "video_id" integer NOT NULL,
  "position" integer DEFAULT 0 NOT NULL
);
CREATE TABLE IF NOT EXISTS "collections" (
  "id" integer DEFAULT nextval('collections_id_seq'::regclass) NOT NULL,
  "title" text NOT NULL,
  "slug" text NOT NULL,
  "description" text,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE IF NOT EXISTS "comment_likes" (
  "comment_id" uuid NOT NULL,
  "user_id" integer NOT NULL,
  "created_at" timestamp with time zone DEFAULT now()
);
CREATE TABLE IF NOT EXISTS "comments" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "post_id" uuid NOT NULL,
  "author_id" integer NOT NULL,
  "body" text NOT NULL,
  "created_at" timestamp with time zone DEFAULT now(),
  "video_id" integer NOT NULL,
  "user_id" integer,
  "user_name" text,
  "user_email" text,
  "text" text,
  "parent_id" uuid
);
CREATE TABLE IF NOT EXISTS "community_channels" (
  "id" integer DEFAULT nextval('community_channels_id_seq'::regclass) NOT NULL,
  "slug" text NOT NULL,
  "name" text NOT NULL,
  "is_public" boolean DEFAULT true,
  "sort_order" integer DEFAULT 0
);
CREATE TABLE IF NOT EXISTS "community_comments" (
  "id" bigint DEFAULT nextval('community_comments_id_seq'::regclass) NOT NULL,
  "post_id" bigint NOT NULL,
  "user_id" integer NOT NULL,
  "body" text NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE IF NOT EXISTS "community_post_likes" (
  "post_id" bigint NOT NULL,
  "user_id" integer NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE IF NOT EXISTS "community_posts" (
  "id" bigint DEFAULT nextval('community_posts_id_seq'::regclass) NOT NULL,
  "user_id" integer NOT NULL,
  "body" text NOT NULL,
  "media_url" text,
  "media_type" text,
  "visibility" text DEFAULT 'public'::text,
  "like_count" integer DEFAULT 0 NOT NULL,
  "comment_count" integer DEFAULT 0 NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL,
  "is_pinned" boolean DEFAULT false,
  "channel_id" integer,
  "last_activity_at" timestamp with time zone DEFAULT now(),
  "title" text,
  "media_folder" text
);
CREATE TABLE IF NOT EXISTS "demo_requests" (
  "id" integer DEFAULT nextval('demo_requests_id_seq'::regclass) NOT NULL,
  "plan_card" text,
  "first_name" text NOT NULL,
  "last_name" text NOT NULL,
  "email" text NOT NULL,
  "company" text,
  "phone" text,
  "heard_about" text,
  "primary_product" text,
  "industry" text,
  "notes" text,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE IF NOT EXISTS "device_activation_codes" (
  "id" integer DEFAULT nextval('device_activation_codes_id_seq'::regclass) NOT NULL,
  "user_id" integer NOT NULL,
  "code" character varying(16) NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "expires_at" timestamp with time zone NOT NULL,
  "used_at" timestamp with time zone,
  "used_by_user_id" integer,
  "meta" jsonb DEFAULT '{}'::jsonb NOT NULL
);
CREATE TABLE IF NOT EXISTS "device_activations" (
  "id" integer DEFAULT nextval('device_activations_id_seq'::regclass) NOT NULL,
  "user_id" integer NOT NULL,
  "code" character varying(12) NOT NULL,
  "expires_at" timestamp with time zone NOT NULL,
  "consumed_at" timestamp with time zone
);
CREATE TABLE IF NOT EXISTS "device_links" (
  "id" integer DEFAULT nextval('device_links_id_seq'::regclass) NOT NULL,
  "device_code" text NOT NULL,
  "user_code" text NOT NULL,
  "user_id" integer,
  "status" text DEFAULT 'pending'::text NOT NULL,
  "device_type" text,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "expires_at" timestamp with time zone NOT NULL,
  "name" text,
  "refresh_hash" text,
  "linked_at" timestamp with time zone,
  "last_seen_at" timestamp with time zone,
  "revoked_at" timestamp with time zone
);
CREATE TABLE IF NOT EXISTS "devices" (
  "id" integer DEFAULT nextval('devices_id_seq'::regclass) NOT NULL,
  "user_id" integer NOT NULL,
  "type" character varying(32),
  "name" character varying(120),
  "last_seen" timestamp with time zone,
  "created_at" timestamp with time zone DEFAULT now(),
  "revoked_at" timestamp with time zone
);
CREATE TABLE IF NOT EXISTS "email_automations" (
  "key" text NOT NULL,
  "enabled" boolean,
  "subject" text,
  "heading" text,
  "body" text,
  "button" text,
  "updated_by" bigint,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL,
  "enabled_at" timestamp with time zone
);
CREATE TABLE IF NOT EXISTS "email_connections" (
  "id" bigint DEFAULT nextval('email_connections_id_seq'::regclass) NOT NULL,
  "provider" text NOT NULL,
  "secrets_enc" text NOT NULL,
  "is_active" boolean DEFAULT true NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL,
  "settings" jsonb,
  "last_sent_at" timestamp with time zone,
  "last_error" text,
  "last_error_at" timestamp with time zone,
  "last_test_at" timestamp with time zone,
  "last_test_ok" boolean
);
CREATE TABLE IF NOT EXISTS "email_job_items" (
  "id" bigint DEFAULT nextval('email_job_items_id_seq'::regclass) NOT NULL,
  "job_id" bigint NOT NULL,
  "user_id" bigint,
  "email" text NOT NULL,
  "status" text DEFAULT 'queued'::text NOT NULL,
  "error" text,
  "sent_at" timestamp with time zone,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE IF NOT EXISTS "email_jobs" (
  "id" bigint DEFAULT nextval('email_jobs_id_seq'::regclass) NOT NULL,
  "created_by" bigint,
  "subject" text NOT NULL,
  "body_html" text,
  "body_text" text,
  "audience" jsonb DEFAULT '{}'::jsonb NOT NULL,
  "status" text DEFAULT 'queued'::text NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE IF NOT EXISTS "email_preferences" (
  "email" text NOT NULL,
  "token" text NOT NULL,
  "unsubscribed_all" boolean DEFAULT false NOT NULL,
  "lists" jsonb DEFAULT '{}'::jsonb NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE IF NOT EXISTS "email_send_log" (
  "id" bigint DEFAULT nextval('email_send_log_id_seq'::regclass) NOT NULL,
  "template_key" text NOT NULL,
  "email" text NOT NULL,
  "subject" text,
  "status" text NOT NULL,
  "detail" text,
  "provider" text,
  "dedupe_key" text,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE IF NOT EXISTS "email_settings" (
  "key" text NOT NULL,
  "value" text,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE IF NOT EXISTS "facebook_connections" (
  "id" integer DEFAULT nextval('facebook_connections_id_seq'::regclass) NOT NULL,
  "admin_id" integer NOT NULL,
  "facebook_user_id" text,
  "access_token" text NOT NULL,
  "token_expires_at" timestamp with time zone,
  "created_at" timestamp with time zone DEFAULT now(),
  "updated_at" timestamp with time zone DEFAULT now()
);
CREATE TABLE IF NOT EXISTS "form_submissions" (
  "id" bigint DEFAULT nextval('form_submissions_id_seq'::regclass) NOT NULL,
  "page_id" integer,
  "page_slug" text,
  "form_id" text NOT NULL,
  "form_title" text,
  "data" jsonb NOT NULL,
  "ip_hash" text,
  "user_agent" text,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "read_at" timestamp with time zone
);
CREATE TABLE IF NOT EXISTS "import_job_items" (
  "id" bigint DEFAULT nextval('import_job_items_id_seq'::regclass) NOT NULL,
  "job_id" bigint NOT NULL,
  "status" text DEFAULT 'queued'::text NOT NULL,
  "source_key" text NOT NULL,
  "source_etag" text,
  "source_size_bytes" bigint,
  "source_last_modified" timestamp with time zone,
  "dest_key" text,
  "dest_url" text,
  "video_id" bigint,
  "error" text,
  "attempts" integer DEFAULT 0 NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE IF NOT EXISTS "import_jobs" (
  "id" bigint DEFAULT nextval('import_jobs_id_seq'::regclass) NOT NULL,
  "source_provider" text NOT NULL,
  "dest_provider" text,
  "mode" text NOT NULL,
  "status" text DEFAULT 'queued'::text NOT NULL,
  "requested_by_admin_id" bigint,
  "started_at" timestamp with time zone,
  "finished_at" timestamp with time zone,
  "settings" jsonb DEFAULT '{}'::jsonb NOT NULL,
  "totals" jsonb DEFAULT '{}'::jsonb NOT NULL,
  "progress" jsonb DEFAULT '{}'::jsonb NOT NULL,
  "last_error" text,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE IF NOT EXISTS "integration_tokens" (
  "id" bigint DEFAULT nextval('integration_tokens_id_seq'::regclass) NOT NULL,
  "user_id" bigint NOT NULL,
  "provider" text NOT NULL,
  "access_token" text,
  "refresh_token" text,
  "token_type" text,
  "scope" text,
  "expiry_date" timestamp with time zone,
  "raw_json" jsonb,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE IF NOT EXISTS "integrations" (
  "id" integer DEFAULT nextval('integrations_id_seq'::regclass) NOT NULL,
  "user_id" integer,
  "provider" character varying(30) NOT NULL,
  "access_token" text NOT NULL,
  "refresh_token" text,
  "expires_at" timestamp without time zone,
  "created_at" timestamp without time zone DEFAULT now()
);
CREATE TABLE IF NOT EXISTS "live_attendance" (
  "id" integer DEFAULT nextval('live_attendance_id_seq'::regclass) NOT NULL,
  "event_id" integer,
  "user_id" integer,
  "joined_at" timestamp with time zone DEFAULT now(),
  "left_at" timestamp with time zone,
  "total_seconds" integer
);
CREATE TABLE IF NOT EXISTS "live_chat_messages" (
  "id" integer DEFAULT nextval('live_chat_messages_id_seq'::regclass) NOT NULL,
  "event_id" integer,
  "user_id" integer,
  "name" text,
  "message" text,
  "created_at" timestamp with time zone DEFAULT now(),
  "deleted_at" timestamp with time zone,
  "deleted_by" integer
);
CREATE TABLE IF NOT EXISTS "live_events" (
  "id" integer DEFAULT nextval('live_events_id_seq'::regclass) NOT NULL,
  "title" text NOT NULL,
  "description" text,
  "start_at" timestamp with time zone,
  "status" text DEFAULT 'scheduled'::text,
  "visibility" text DEFAULT 'unlisted'::text,
  "is_premium" boolean DEFAULT false,
  "price_cents" integer,
  "thumbnail_url" text,
  "created_by" integer,
  "provider" text,
  "provider_stream_id" text,
  "ingest_url" text,
  "stream_key" text,
  "playback_id" text,
  "recording_enabled" boolean DEFAULT true,
  "created_at" timestamp with time zone DEFAULT now(),
  "updated_at" timestamp with time zone DEFAULT now(),
  "record" boolean DEFAULT false NOT NULL,
  "rtmp_ingest" text,
  "hls_url" text,
  "vod_video_id" bigint,
  "started_at" timestamp with time zone,
  "ended_at" timestamp with time zone,
  "vod_hls_url" text
);
CREATE TABLE IF NOT EXISTS "live_registrations" (
  "id" integer DEFAULT nextval('live_registrations_id_seq'::regclass) NOT NULL,
  "event_id" integer,
  "user_id" integer,
  "email" text,
  "name" text,
  "created_at" timestamp with time zone DEFAULT now()
);
CREATE TABLE IF NOT EXISTS "live_reminder_sends" (
  "event_key" text NOT NULL,
  "sent_count" integer DEFAULT 0 NOT NULL,
  "sent_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE IF NOT EXISTS "live_reminders" (
  "id" bigint DEFAULT nextval('live_reminders_id_seq'::regclass) NOT NULL,
  "email" text NOT NULL,
  "user_id" integer,
  "token" text NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "unsubscribed_at" timestamp with time zone
);
CREATE TABLE IF NOT EXISTS "live_schedules" (
  "channel_id" text NOT NULL,
  "next_live_datetime" timestamp with time zone,
  "created_at" timestamp with time zone DEFAULT now(),
  "updated_at" timestamp with time zone DEFAULT now()
);
CREATE TABLE IF NOT EXISTS "notifications" (
  "id" integer DEFAULT nextval('notifications_id_seq'::regclass) NOT NULL,
  "user_id" integer,
  "type" character varying(50),
  "title" character varying(255),
  "message" text,
  "sent_at" timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
  "is_read" boolean DEFAULT false,
  "created_at" timestamp without time zone DEFAULT now(),
  "read_at" timestamp with time zone,
  "body" text,
  "channel" text,
  "data" jsonb DEFAULT '{}'::jsonb,
  "payload" jsonb DEFAULT '{}'::jsonb
);
CREATE TABLE IF NOT EXISTS "oauth_states" (
  "id" bigint DEFAULT nextval('oauth_states_id_seq'::regclass) NOT NULL,
  "user_id" bigint NOT NULL,
  "provider" text NOT NULL,
  "state" text NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "expires_at" timestamp with time zone NOT NULL
);
CREATE TABLE IF NOT EXISTS "pages" (
  "id" integer DEFAULT nextval('pages_id_seq'::regclass) NOT NULL,
  "slug" text NOT NULL,
  "title" text NOT NULL,
  "content_html" text DEFAULT ''::text,
  "published" boolean DEFAULT false,
  "is_homepage" boolean DEFAULT false,
  "created_at" timestamp with time zone DEFAULT now(),
  "updated_at" timestamp with time zone DEFAULT now(),
  "status" text DEFAULT 'draft'::text NOT NULL,
  "access" text DEFAULT 'public'::text NOT NULL,
  "draft_json" jsonb,
  "draft_html" text,
  "published_json" jsonb,
  "published_html" text,
  "seo_title" text,
  "seo_description" text,
  "content_json" jsonb,
  "excerpt" text,
  "hero_image_url" text,
  "published_at" timestamp without time zone,
  "seo_image_url" text,
  "seo_noindex" boolean DEFAULT false NOT NULL,
  "publish_at" timestamp with time zone,
  "scheduled_by" integer
);
CREATE TABLE IF NOT EXISTS "plans" (
  "id" integer DEFAULT nextval('plans_id_seq'::regclass) NOT NULL,
  "name" character varying(50),
  "price" numeric(10,2),
  "interval" character varying(20),
  "stripe_plan_id" character varying(255),
  "is_active" boolean DEFAULT true,
  "paypal_plan_id" text,
  "code" text
);
CREATE TABLE IF NOT EXISTS "playlist_videos" (
  "playlist_id" bigint NOT NULL,
  "video_id" bigint NOT NULL,
  "sort_index" integer DEFAULT 0 NOT NULL,
  "added_at" timestamp without time zone DEFAULT now()
);
CREATE TABLE IF NOT EXISTS "playlists" (
  "id" bigint DEFAULT nextval('playlists_id_seq'::regclass) NOT NULL,
  "title" character varying(200) NOT NULL,
  "slug" text,
  "description" text,
  "thumbnail_url" text,
  "visibility" character varying(20) DEFAULT 'public'::character varying NOT NULL,
  "metadata" jsonb DEFAULT '{}'::jsonb,
  "created_by" bigint,
  "created_at" timestamp without time zone DEFAULT now(),
  "updated_at" timestamp without time zone DEFAULT now(),
  "featured_category_id" integer,
  "is_series" boolean DEFAULT false,
  "series_tagline" text,
  "series_cover_url" text,
  "series_trailer_video_id" integer,
  "series_order" integer DEFAULT 0
);
CREATE TABLE IF NOT EXISTS "post_likes" (
  "post_id" uuid NOT NULL,
  "user_id" integer NOT NULL,
  "created_at" timestamp with time zone DEFAULT now()
);
CREATE TABLE IF NOT EXISTS "posts" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "author_id" integer NOT NULL,
  "body" text,
  "media_url" text,
  "media_type" text,
  "pinned" boolean DEFAULT false,
  "created_at" timestamp with time zone DEFAULT now()
);
CREATE TABLE IF NOT EXISTS "profiles" (
  "user_id" integer NOT NULL,
  "display_name" text NOT NULL,
  "avatar_url" text,
  "role" text DEFAULT 'member'::text NOT NULL,
  "created_at" timestamp with time zone DEFAULT timezone('utc'::text, now())
);
CREATE TABLE IF NOT EXISTS "reports" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "ref_type" text NOT NULL,
  "ref_id" uuid NOT NULL,
  "reporter_id" integer NOT NULL,
  "reason" text,
  "created_at" timestamp with time zone DEFAULT now()
);
CREATE TABLE IF NOT EXISTS "resources" (
  "id" integer DEFAULT nextval('resources_id_seq'::regclass) NOT NULL,
  "owner_user_id" integer,
  "video_id" integer,
  "collection_id" integer,
  "type" text NOT NULL,
  "title" text,
  "zoom_join_url" text,
  "required_plan" text,
  "visibility" text DEFAULT 'members'::text,
  "created_at" timestamp without time zone DEFAULT now(),
  "url" text,
  "description" text,
  "sort_order" integer DEFAULT 0 NOT NULL,
  "is_active" boolean DEFAULT true NOT NULL,
  "updated_at" timestamp without time zone DEFAULT now() NOT NULL,
  "access" character varying(30)
);
CREATE TABLE IF NOT EXISTS "site_design_settings" (
  "setting_key" text NOT NULL,
  "draft_json" jsonb,
  "published_json" jsonb,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL,
  "published_at" timestamp with time zone
);
CREATE TABLE IF NOT EXISTS "site_live_chat" (
  "id" bigint DEFAULT nextval('site_live_chat_id_seq'::regclass) NOT NULL,
  "user_id" integer NOT NULL,
  "name" text NOT NULL,
  "message" text NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "deleted_at" timestamp with time zone,
  "deleted_by" integer
);
CREATE TABLE IF NOT EXISTS "site_nav" (
  "id" integer DEFAULT nextval('site_nav_id_seq'::regclass) NOT NULL,
  "label" text NOT NULL,
  "url" text NOT NULL,
  "sort" integer DEFAULT 0
);
CREATE TABLE IF NOT EXISTS "site_navigation" (
  "menu_key" text NOT NULL,
  "draft_items" jsonb,
  "published_items" jsonb,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL,
  "published_at" timestamp with time zone
);
CREATE TABLE IF NOT EXISTS "site_pages" (
  "id" integer DEFAULT nextval('site_pages_id_seq'::regclass) NOT NULL,
  "title" text NOT NULL,
  "slug" text NOT NULL,
  "status" text DEFAULT 'public'::text,
  "blocks" jsonb DEFAULT '[]'::jsonb,
  "updated_at" timestamp with time zone DEFAULT now()
);
CREATE TABLE IF NOT EXISTS "site_settings" (
  "id" integer DEFAULT nextval('site_settings_id_seq'::regclass) NOT NULL,
  "brand_color" text DEFAULT '#006aff'::text,
  "color_scheme" text DEFAULT 'light'::text,
  "logo_url" text,
  "maintenance" boolean DEFAULT false,
  "updated_at" timestamp with time zone DEFAULT now(),
  "favicon_url" text,
  "site_name" text
);
CREATE TABLE IF NOT EXISTS "storage_connections" (
  "id" bigint DEFAULT nextval('storage_connections_id_seq'::regclass) NOT NULL,
  "provider" text NOT NULL,
  "name" text DEFAULT ''::text NOT NULL,
  "config" jsonb DEFAULT '{}'::jsonb NOT NULL,
  "secrets_enc" text DEFAULT ''::text NOT NULL,
  "is_active" boolean DEFAULT false NOT NULL,
  "last_test_ok" boolean DEFAULT false NOT NULL,
  "last_test_at" timestamp with time zone,
  "last_test_error" text,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE IF NOT EXISTS "subscription_addons" (
  "id" integer DEFAULT nextval('subscription_addons_id_seq'::regclass) NOT NULL,
  "user_id" integer NOT NULL,
  "subscr_id" integer,
  "sku" text NOT NULL,
  "quantity" integer DEFAULT 1 NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE IF NOT EXISTS "subscription_plans" (
  "id" integer DEFAULT nextval('subscription_plans_id_seq'::regclass) NOT NULL,
  "title" text NOT NULL,
  "description_html" text DEFAULT ''::text,
  "price_cents" integer DEFAULT 0 NOT NULL,
  "currency" text DEFAULT 'USD'::text NOT NULL,
  "interval" text DEFAULT 'month'::text NOT NULL,
  "status" text DEFAULT 'public'::text NOT NULL,
  "trial_days" integer DEFAULT 0 NOT NULL,
  "allow_pausing" boolean DEFAULT true NOT NULL,
  "thumbnail_url" text,
  "total_subscribers" integer DEFAULT 0 NOT NULL,
  "content_count" integer DEFAULT 0 NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL,
  "description" text,
  "in_trial_days" integer DEFAULT 0 NOT NULL,
  "live_hours_limit" integer,
  "storage_hours_limit" integer,
  "code" text,
  "paypal_plan_id" text,
  "provider_plan_id" text,
  "provider_ref" text
);
CREATE TABLE IF NOT EXISTS "subscriptions" (
  "id" integer DEFAULT nextval('subscriptions_id_seq'::regclass) NOT NULL,
  "user_id" integer,
  "plan_id" integer,
  "stripe_customer_id" character varying(255),
  "stripe_subscription_id" character varying(255),
  "status" character varying(50),
  "started_at" timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
  "plan" text DEFAULT 'free'::text NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "canceled_at" timestamp with time zone,
  "plan_code" character varying(50),
  "current_period_end" timestamp with time zone,
  "renews_at" timestamp with time zone,
  "portal_url" text,
  "provider" text,
  "provider_ref" text,
  "cancelled_at" timestamp with time zone GENERATED ALWAYS AS (canceled_at) STORED,
  "plan_title" text,
  "interval" text,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE IF NOT EXISTS "usage_counters" (
  "id" integer DEFAULT nextval('usage_counters_id_seq'::regclass) NOT NULL,
  "user_id" integer NOT NULL,
  "metric" text NOT NULL,
  "period_start" date NOT NULL,
  "period_end" date NOT NULL,
  "amount" numeric DEFAULT 0 NOT NULL
);
CREATE TABLE IF NOT EXISTS "usage_events" (
  "id" integer DEFAULT nextval('usage_events_id_seq'::regclass) NOT NULL,
  "user_id" integer NOT NULL,
  "metric" text NOT NULL,
  "amount" numeric NOT NULL,
  "meta" jsonb,
  "occurred_at" timestamp with time zone DEFAULT now() NOT NULL,
  "created_at" timestamp with time zone DEFAULT now()
);
CREATE TABLE IF NOT EXISTS "user_devices" (
  "id" integer DEFAULT nextval('user_devices_id_seq'::regclass) NOT NULL,
  "user_id" integer NOT NULL,
  "platform" text,
  "name" text,
  "token_hash" text NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "last_seen_at" timestamp with time zone
);
CREATE TABLE IF NOT EXISTS "user_playlist_videos" (
  "playlist_id" bigint NOT NULL,
  "video_id" bigint NOT NULL,
  "added_by" bigint NOT NULL,
  "sort_index" integer,
  "added_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE IF NOT EXISTS "user_playlists" (
  "id" bigint DEFAULT nextval('user_playlists_id_seq'::regclass) NOT NULL,
  "created_by" bigint NOT NULL,
  "title" text NOT NULL,
  "description" text,
  "slug" text,
  "is_public" boolean DEFAULT false NOT NULL,
  "is_favorites" boolean DEFAULT false NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE IF NOT EXISTS "user_push_tokens" (
  "id" integer DEFAULT nextval('user_push_tokens_id_seq'::regclass) NOT NULL,
  "user_id" integer,
  "token" text NOT NULL,
  "created_at" timestamp without time zone DEFAULT now(),
  "platform" text
);
CREATE TABLE IF NOT EXISTS "user_watchlist" (
  "id" integer DEFAULT nextval('user_watchlist_id_seq'::regclass) NOT NULL,
  "user_id" integer NOT NULL,
  "video_id" integer NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE IF NOT EXISTS "users" (
  "id" integer DEFAULT nextval('users_id_seq'::regclass) NOT NULL,
  "name" character varying(100),
  "email" character varying(100) NOT NULL,
  "role" character varying(20) DEFAULT 'user'::character varying,
  "created_at" timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
  "password_hash" text,
  "plan_code" character varying(50),
  "verify_token" text,
  "reset_token" text,
  "password" text,
  "phone" text,
  "organization" text,
  "reset_token_expires" timestamp with time zone,
  "is_owner" boolean DEFAULT false NOT NULL,
  "access_groups" text[] DEFAULT '{}'::text[] NOT NULL
);
CREATE TABLE IF NOT EXISTS "video_views" (
  "id" integer DEFAULT nextval('video_views_id_seq'::regclass) NOT NULL,
  "user_id" integer,
  "video_id" integer,
  "watched_at" timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS "videos" (
  "id" integer DEFAULT nextval('videos_id_seq'::regclass) NOT NULL,
  "title" character varying(255) NOT NULL,
  "description" text,
  "category_id" integer,
  "video_url" text NOT NULL,
  "thumbnail_url" text,
  "duration" integer,
  "published_at" timestamp without time zone,
  "created_by" integer,
  "created_at" timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
  "is_premium" boolean DEFAULT true NOT NULL,
  "visibility" text DEFAULT 'private'::text NOT NULL,
  "status" text DEFAULT 'ready'::text NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL,
  "metadata" jsonb DEFAULT '{}'::jsonb NOT NULL,
  "short_description" text,
  "duration_seconds" integer DEFAULT 0,
  "size_gb" numeric(12,3),
  "free_preview_seconds" integer DEFAULT 0 NOT NULL,
  "is_published" boolean DEFAULT false,
  "sort_order" integer,
  "processing_status" character varying(20) DEFAULT 'queued'::character varying NOT NULL,
  "processing_error" text,
  "processing_updated_at" timestamp without time zone DEFAULT now(),
  "wasabi_bucket" text,
  "wasabi_key" text,
  "wasabi_region" text,
  "wasabi_endpoint" text,
  "source_type" text,
  "source_meta" jsonb,
  "bunny_video_id" text,
  "bunny_library_id" text,
  "provider" text,
  "provider_key" text,
  "embed_url" text,
  "playback_url" text,
  "preview_video_url" text,
  "preview_embed_url" text,
  "preview_bunny_video_id" text,
  "preview_duration_seconds" integer DEFAULT 0,
  "access_group" text
);
CREATE TABLE IF NOT EXISTS "wasabi_index_state" (
  "prefix" text NOT NULL,
  "last_sync_at" timestamp with time zone,
  "last_full_sync_at" timestamp with time zone,
  "synced_count" bigint DEFAULT 0 NOT NULL,
  "last_error" text,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE IF NOT EXISTS "wasabi_object_index" (
  "id" bigint DEFAULT nextval('wasabi_object_index_id_seq'::regclass) NOT NULL,
  "prefix" text DEFAULT ''::text NOT NULL,
  "key" text NOT NULL,
  "size" bigint DEFAULT 0 NOT NULL,
  "last_modified" timestamp with time zone,
  "etag" text,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE IF NOT EXISTS "watch_progress" (
  "id" integer DEFAULT nextval('watch_progress_id_seq'::regclass) NOT NULL,
  "user_id" text NOT NULL,
  "video_id" integer NOT NULL,
  "position_seconds" integer DEFAULT 0 NOT NULL,
  "duration_seconds" integer,
  "completed" boolean DEFAULT false NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL
);

ALTER TABLE admin_team_roles ADD CONSTRAINT "admin_team_roles_pkey" PRIMARY KEY (user_id, role);
ALTER TABLE analytics_events ADD CONSTRAINT "analytics_events_pkey" PRIMARY KEY (id);
ALTER TABLE calendar_event_exceptions ADD CONSTRAINT "calendar_event_exceptions_pkey" PRIMARY KEY (id);
ALTER TABLE calendar_event_series ADD CONSTRAINT "calendar_event_series_pkey" PRIMARY KEY (id);
ALTER TABLE calendar_events ADD CONSTRAINT "calendar_events_pkey" PRIMARY KEY (id);
ALTER TABLE calendar_series ADD CONSTRAINT "calendar_series_pkey" PRIMARY KEY (id);
ALTER TABLE calendar_series_exceptions ADD CONSTRAINT "calendar_series_exceptions_pkey" PRIMARY KEY (id);
ALTER TABLE categories ADD CONSTRAINT "categories_pkey" PRIMARY KEY (id);
ALTER TABLE channel_pages ADD CONSTRAINT "channel_pages_pkey" PRIMARY KEY (id);
ALTER TABLE channels ADD CONSTRAINT "channels_pkey" PRIMARY KEY (id);
ALTER TABLE cloud_imports ADD CONSTRAINT "cloud_imports_pkey" PRIMARY KEY (id);
ALTER TABLE cloud_storage_connections ADD CONSTRAINT "cloud_storage_connections_pkey" PRIMARY KEY (id);
ALTER TABLE cms_media ADD CONSTRAINT "cms_media_pkey" PRIMARY KEY (id);
ALTER TABLE cms_page_revisions ADD CONSTRAINT "cms_page_revisions_pkey" PRIMARY KEY (id);
ALTER TABLE cms_reusable_sections ADD CONSTRAINT "cms_reusable_sections_pkey" PRIMARY KEY (id);
ALTER TABLE collection_videos ADD CONSTRAINT "collection_videos_pkey" PRIMARY KEY (collection_id, video_id);
ALTER TABLE collections ADD CONSTRAINT "collections_pkey" PRIMARY KEY (id);
ALTER TABLE comment_likes ADD CONSTRAINT "comment_likes_pkey" PRIMARY KEY (comment_id, user_id);
ALTER TABLE comments ADD CONSTRAINT "comments_pkey" PRIMARY KEY (id);
ALTER TABLE community_channels ADD CONSTRAINT "community_channels_pkey" PRIMARY KEY (id);
ALTER TABLE community_comments ADD CONSTRAINT "community_comments_pkey" PRIMARY KEY (id);
ALTER TABLE community_post_likes ADD CONSTRAINT "community_post_likes_pkey" PRIMARY KEY (post_id, user_id);
ALTER TABLE community_posts ADD CONSTRAINT "community_posts_pkey" PRIMARY KEY (id);
ALTER TABLE demo_requests ADD CONSTRAINT "demo_requests_pkey" PRIMARY KEY (id);
ALTER TABLE device_activation_codes ADD CONSTRAINT "device_activation_codes_pkey" PRIMARY KEY (id);
ALTER TABLE device_activations ADD CONSTRAINT "device_activations_pkey" PRIMARY KEY (id);
ALTER TABLE device_links ADD CONSTRAINT "device_links_pkey" PRIMARY KEY (id);
ALTER TABLE devices ADD CONSTRAINT "devices_pkey" PRIMARY KEY (id);
ALTER TABLE email_automations ADD CONSTRAINT "email_automations_pkey" PRIMARY KEY (key);
ALTER TABLE email_connections ADD CONSTRAINT "email_connections_pkey" PRIMARY KEY (id);
ALTER TABLE email_job_items ADD CONSTRAINT "email_job_items_pkey" PRIMARY KEY (id);
ALTER TABLE email_jobs ADD CONSTRAINT "email_jobs_pkey" PRIMARY KEY (id);
ALTER TABLE email_preferences ADD CONSTRAINT "email_preferences_pkey" PRIMARY KEY (email);
ALTER TABLE email_send_log ADD CONSTRAINT "email_send_log_pkey" PRIMARY KEY (id);
ALTER TABLE email_settings ADD CONSTRAINT "email_settings_pkey" PRIMARY KEY (key);
ALTER TABLE facebook_connections ADD CONSTRAINT "facebook_connections_pkey" PRIMARY KEY (id);
ALTER TABLE form_submissions ADD CONSTRAINT "form_submissions_pkey" PRIMARY KEY (id);
ALTER TABLE import_job_items ADD CONSTRAINT "import_job_items_pkey" PRIMARY KEY (id);
ALTER TABLE import_jobs ADD CONSTRAINT "import_jobs_pkey" PRIMARY KEY (id);
ALTER TABLE integration_tokens ADD CONSTRAINT "integration_tokens_pkey" PRIMARY KEY (id);
ALTER TABLE integrations ADD CONSTRAINT "integrations_pkey" PRIMARY KEY (id);
ALTER TABLE live_attendance ADD CONSTRAINT "live_attendance_pkey" PRIMARY KEY (id);
ALTER TABLE live_chat_messages ADD CONSTRAINT "live_chat_messages_pkey" PRIMARY KEY (id);
ALTER TABLE live_events ADD CONSTRAINT "live_events_pkey" PRIMARY KEY (id);
ALTER TABLE live_registrations ADD CONSTRAINT "live_registrations_pkey" PRIMARY KEY (id);
ALTER TABLE live_reminder_sends ADD CONSTRAINT "live_reminder_sends_pkey" PRIMARY KEY (event_key);
ALTER TABLE live_reminders ADD CONSTRAINT "live_reminders_pkey" PRIMARY KEY (id);
ALTER TABLE live_schedules ADD CONSTRAINT "live_schedules_pkey" PRIMARY KEY (channel_id);
ALTER TABLE notifications ADD CONSTRAINT "notifications_pkey" PRIMARY KEY (id);
ALTER TABLE oauth_states ADD CONSTRAINT "oauth_states_pkey" PRIMARY KEY (id);
ALTER TABLE pages ADD CONSTRAINT "pages_pkey" PRIMARY KEY (id);
ALTER TABLE plans ADD CONSTRAINT "plans_pkey" PRIMARY KEY (id);
ALTER TABLE playlist_videos ADD CONSTRAINT "playlist_videos_pkey" PRIMARY KEY (playlist_id, video_id);
ALTER TABLE playlists ADD CONSTRAINT "playlists_pkey" PRIMARY KEY (id);
ALTER TABLE post_likes ADD CONSTRAINT "post_likes_pkey" PRIMARY KEY (post_id, user_id);
ALTER TABLE posts ADD CONSTRAINT "posts_pkey" PRIMARY KEY (id);
ALTER TABLE profiles ADD CONSTRAINT "profiles_pkey" PRIMARY KEY (user_id);
ALTER TABLE reports ADD CONSTRAINT "reports_pkey" PRIMARY KEY (id);
ALTER TABLE resources ADD CONSTRAINT "resources_pkey" PRIMARY KEY (id);
ALTER TABLE site_design_settings ADD CONSTRAINT "site_design_settings_pkey" PRIMARY KEY (setting_key);
ALTER TABLE site_live_chat ADD CONSTRAINT "site_live_chat_pkey" PRIMARY KEY (id);
ALTER TABLE site_nav ADD CONSTRAINT "site_nav_pkey" PRIMARY KEY (id);
ALTER TABLE site_navigation ADD CONSTRAINT "site_navigation_pkey" PRIMARY KEY (menu_key);
ALTER TABLE site_pages ADD CONSTRAINT "site_pages_pkey" PRIMARY KEY (id);
ALTER TABLE site_settings ADD CONSTRAINT "site_settings_pkey" PRIMARY KEY (id);
ALTER TABLE storage_connections ADD CONSTRAINT "storage_connections_pkey" PRIMARY KEY (id);
ALTER TABLE subscription_addons ADD CONSTRAINT "subscription_addons_pkey" PRIMARY KEY (id);
ALTER TABLE subscription_plans ADD CONSTRAINT "subscription_plans_pkey" PRIMARY KEY (id);
ALTER TABLE subscriptions ADD CONSTRAINT "subscriptions_pkey" PRIMARY KEY (id);
ALTER TABLE usage_counters ADD CONSTRAINT "usage_counters_pkey" PRIMARY KEY (id);
ALTER TABLE usage_events ADD CONSTRAINT "usage_events_pkey" PRIMARY KEY (id);
ALTER TABLE user_devices ADD CONSTRAINT "user_devices_pkey" PRIMARY KEY (id);
ALTER TABLE user_playlist_videos ADD CONSTRAINT "user_playlist_videos_pkey" PRIMARY KEY (playlist_id, video_id);
ALTER TABLE user_playlists ADD CONSTRAINT "user_playlists_pkey" PRIMARY KEY (id);
ALTER TABLE user_push_tokens ADD CONSTRAINT "user_push_tokens_pkey" PRIMARY KEY (id);
ALTER TABLE user_watchlist ADD CONSTRAINT "user_watchlist_pkey" PRIMARY KEY (id);
ALTER TABLE users ADD CONSTRAINT "users_pkey" PRIMARY KEY (id);
ALTER TABLE video_views ADD CONSTRAINT "video_views_pkey" PRIMARY KEY (id);
ALTER TABLE videos ADD CONSTRAINT "videos_pkey" PRIMARY KEY (id);
ALTER TABLE wasabi_index_state ADD CONSTRAINT "wasabi_index_state_pkey" PRIMARY KEY (prefix);
ALTER TABLE wasabi_object_index ADD CONSTRAINT "wasabi_object_index_pkey" PRIMARY KEY (id);
ALTER TABLE watch_progress ADD CONSTRAINT "watch_progress_pkey" PRIMARY KEY (id);
ALTER TABLE calendar_series_exceptions ADD CONSTRAINT "calendar_series_exceptions_series_id_date_key" UNIQUE (series_id, date);
ALTER TABLE categories ADD CONSTRAINT "categories_slug_key" UNIQUE (slug);
ALTER TABLE collections ADD CONSTRAINT "collections_slug_key" UNIQUE (slug);
ALTER TABLE community_channels ADD CONSTRAINT "community_channels_slug_key" UNIQUE (slug);
ALTER TABLE device_activation_codes ADD CONSTRAINT "device_activation_codes_code_key" UNIQUE (code);
ALTER TABLE device_activations ADD CONSTRAINT "device_activations_code_key" UNIQUE (code);
ALTER TABLE device_links ADD CONSTRAINT "device_links_device_code_key" UNIQUE (device_code);
ALTER TABLE device_links ADD CONSTRAINT "device_links_user_code_key" UNIQUE (user_code);
ALTER TABLE email_preferences ADD CONSTRAINT "email_preferences_token_key" UNIQUE (token);
ALTER TABLE email_send_log ADD CONSTRAINT "email_send_log_dedupe_key_key" UNIQUE (dedupe_key);
ALTER TABLE import_job_items ADD CONSTRAINT "import_job_items_job_id_source_key_key" UNIQUE (job_id, source_key);
ALTER TABLE integration_tokens ADD CONSTRAINT "integration_tokens_user_id_provider_key" UNIQUE (user_id, provider);
ALTER TABLE live_reminders ADD CONSTRAINT "live_reminders_token_key" UNIQUE (token);
ALTER TABLE oauth_states ADD CONSTRAINT "oauth_states_provider_state_key" UNIQUE (provider, state);
ALTER TABLE pages ADD CONSTRAINT "pages_slug_key" UNIQUE (slug);
ALTER TABLE playlists ADD CONSTRAINT "playlists_slug_key" UNIQUE (slug);
ALTER TABLE profiles ADD CONSTRAINT "profiles_user_id_key" UNIQUE (user_id);
ALTER TABLE site_pages ADD CONSTRAINT "site_pages_slug_key" UNIQUE (slug);
ALTER TABLE subscriptions ADD CONSTRAINT "uniq_sub_user" UNIQUE (user_id);
ALTER TABLE usage_counters ADD CONSTRAINT "usage_counters_user_id_metric_period_start_period_end_key" UNIQUE (user_id, metric, period_start, period_end);
ALTER TABLE user_devices ADD CONSTRAINT "user_devices_token_hash_key" UNIQUE (token_hash);
ALTER TABLE user_playlists ADD CONSTRAINT "user_playlists_slug_key" UNIQUE (slug);
ALTER TABLE user_push_tokens ADD CONSTRAINT "user_push_tokens_token_key" UNIQUE (token);
ALTER TABLE user_watchlist ADD CONSTRAINT "user_watchlist_user_id_video_id_key" UNIQUE (user_id, video_id);
ALTER TABLE users ADD CONSTRAINT "users_email_key" UNIQUE (email);
ALTER TABLE wasabi_object_index ADD CONSTRAINT "wasabi_object_index_prefix_key_key" UNIQUE (prefix, key);
ALTER TABLE watch_progress ADD CONSTRAINT "watch_progress_user_id_video_id_key" UNIQUE (user_id, video_id);
ALTER TABLE admin_team_roles ADD CONSTRAINT "admin_team_roles_role_chk" CHECK ((role = ANY (ARRAY['website'::text, 'content'::text, 'video_upload'::text, 'community'::text, 'marketing'::text, 'plans'::text, 'support'::text])));
ALTER TABLE analytics_events ADD CONSTRAINT "analytics_events_event_type_check" CHECK ((event_type = ANY (ARRAY['video_play'::text, 'video_progress'::text, 'video_complete'::text, 'live_open'::text, 'live_progress'::text, 'live_leave'::text])));
ALTER TABLE categories ADD CONSTRAINT "categories_type_check" CHECK (((type)::text = ANY (ARRAY[('series'::character varying)::text, ('sermon'::character varying)::text, ('event'::character varying)::text])));
ALTER TABLE channel_pages ADD CONSTRAINT "channel_pages_slug_lower_chk" CHECK ((slug = lower(slug)));
ALTER TABLE channels ADD CONSTRAINT "channels_slug_lower_chk" CHECK ((slug = lower(slug)));
ALTER TABLE cms_media ADD CONSTRAINT "cms_media_dims_chk" CHECK ((((width IS NULL) OR (width > 0)) AND ((height IS NULL) OR (height > 0))));
ALTER TABLE cms_media ADD CONSTRAINT "cms_media_size_chk" CHECK (((size_bytes IS NULL) OR (size_bytes >= 0)));
ALTER TABLE cms_media ADD CONSTRAINT "cms_media_source_chk" CHECK ((source = ANY (ARRAY['upload'::text, 'import'::text])));
ALTER TABLE cms_media ADD CONSTRAINT "cms_media_url_len" CHECK (((char_length(url) >= 1) AND (char_length(url) <= 2048)));
ALTER TABLE cms_page_revisions ADD CONSTRAINT "cms_page_revisions_kind_chk" CHECK ((kind = ANY (ARRAY['draft'::text, 'publish'::text, 'before_restore'::text])));
ALTER TABLE cms_reusable_sections ADD CONSTRAINT "cms_reusable_sections_category_len" CHECK (((category IS NULL) OR (char_length(category) <= 60)));
ALTER TABLE cms_reusable_sections ADD CONSTRAINT "cms_reusable_sections_json_object" CHECK ((jsonb_typeof(section_json) = 'object'::text));
ALTER TABLE cms_reusable_sections ADD CONSTRAINT "cms_reusable_sections_name_len" CHECK (((char_length(btrim(name)) >= 1) AND (char_length(btrim(name)) <= 120)));
ALTER TABLE form_submissions ADD CONSTRAINT "form_submissions_data_object" CHECK ((jsonb_typeof(data) = 'object'::text));
ALTER TABLE import_job_items ADD CONSTRAINT "import_job_items_status_check" CHECK ((status = ANY (ARRAY['queued'::text, 'skipped'::text, 'validating'::text, 'copying'::text, 'importing'::text, 'completed'::text, 'failed'::text, 'retrying'::text])));
ALTER TABLE import_jobs ADD CONSTRAINT "import_jobs_dest_provider_check" CHECK ((dest_provider = 'bunny'::text));
ALTER TABLE import_jobs ADD CONSTRAINT "import_jobs_mode_check" CHECK ((mode = ANY (ARRAY['remote'::text, 'copy_to_bunny'::text])));
ALTER TABLE import_jobs ADD CONSTRAINT "import_jobs_source_provider_check" CHECK ((source_provider = 'wasabi'::text));
ALTER TABLE import_jobs ADD CONSTRAINT "import_jobs_status_check" CHECK ((status = ANY (ARRAY['queued'::text, 'scanning'::text, 'ready'::text, 'running'::text, 'paused'::text, 'completed'::text, 'failed'::text, 'canceled'::text])));
ALTER TABLE notifications ADD CONSTRAINT "notifications_type_check" CHECK (((type)::text = ANY (ARRAY[('push'::character varying)::text, ('email'::character varying)::text])));
ALTER TABLE reports ADD CONSTRAINT "reports_ref_type_check" CHECK ((ref_type = ANY (ARRAY['post'::text, 'comment'::text])));
ALTER TABLE site_live_chat ADD CONSTRAINT "site_live_chat_message_check" CHECK (((char_length(message) >= 1) AND (char_length(message) <= 500)));
ALTER TABLE storage_connections ADD CONSTRAINT "storage_connections_provider_check" CHECK ((provider = ANY (ARRAY['wasabi'::text, 'bunny'::text])));
ALTER TABLE subscription_plans ADD CONSTRAINT "subscription_plans_interval_check" CHECK (("interval" = ANY (ARRAY['month'::text, 'year'::text])));
ALTER TABLE subscription_plans ADD CONSTRAINT "subscription_plans_status_check" CHECK ((status = ANY (ARRAY['public'::text, 'private'::text, 'archived'::text])));
ALTER TABLE calendar_event_exceptions ADD CONSTRAINT "calendar_event_exceptions_series_id_fkey" FOREIGN KEY (series_id) REFERENCES calendar_event_series(id) ON DELETE CASCADE;
ALTER TABLE calendar_series_exceptions ADD CONSTRAINT "calendar_series_exceptions_series_id_fkey" FOREIGN KEY (series_id) REFERENCES calendar_series(id) ON DELETE CASCADE;
ALTER TABLE categories ADD CONSTRAINT "categories_created_by_fkey" FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE CASCADE;
ALTER TABLE channel_pages ADD CONSTRAINT "channel_pages_channel_id_fkey" FOREIGN KEY (channel_id) REFERENCES channels(id) ON DELETE CASCADE;
ALTER TABLE channels ADD CONSTRAINT "channels_owner_fk" FOREIGN KEY (owner_id) REFERENCES users(id) ON DELETE CASCADE;
ALTER TABLE channels ADD CONSTRAINT "channels_owner_user_id_fkey" FOREIGN KEY (owner_user_id) REFERENCES users(id) ON DELETE CASCADE;
ALTER TABLE channels ADD CONSTRAINT "fk_channels_user" FOREIGN KEY (owner_user_id) REFERENCES users(id);
ALTER TABLE collection_videos ADD CONSTRAINT "collection_videos_collection_id_fkey" FOREIGN KEY (collection_id) REFERENCES collections(id) ON DELETE CASCADE;
ALTER TABLE collection_videos ADD CONSTRAINT "collection_videos_video_id_fkey" FOREIGN KEY (video_id) REFERENCES videos(id) ON DELETE CASCADE;
ALTER TABLE comment_likes ADD CONSTRAINT "comment_likes_comment_id_fkey" FOREIGN KEY (comment_id) REFERENCES comments(id) ON DELETE CASCADE;
ALTER TABLE comment_likes ADD CONSTRAINT "comment_likes_user_id_fkey" FOREIGN KEY (user_id) REFERENCES profiles(user_id) ON DELETE CASCADE;
ALTER TABLE comments ADD CONSTRAINT "comments_author_id_fkey" FOREIGN KEY (author_id) REFERENCES profiles(user_id) ON DELETE CASCADE;
ALTER TABLE comments ADD CONSTRAINT "comments_parent_id_fkey" FOREIGN KEY (parent_id) REFERENCES comments(id);
ALTER TABLE community_comments ADD CONSTRAINT "community_comments_post_id_fkey" FOREIGN KEY (post_id) REFERENCES community_posts(id) ON DELETE CASCADE;
ALTER TABLE community_comments ADD CONSTRAINT "community_comments_user_id_fkey" FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;
ALTER TABLE community_post_likes ADD CONSTRAINT "community_post_likes_post_id_fkey" FOREIGN KEY (post_id) REFERENCES community_posts(id) ON DELETE CASCADE;
ALTER TABLE community_post_likes ADD CONSTRAINT "community_post_likes_user_id_fkey" FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;
ALTER TABLE community_posts ADD CONSTRAINT "community_posts_channel_id_fkey" FOREIGN KEY (channel_id) REFERENCES community_channels(id) ON DELETE SET NULL;
ALTER TABLE community_posts ADD CONSTRAINT "community_posts_user_id_fkey" FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;
ALTER TABLE device_activation_codes ADD CONSTRAINT "device_activation_codes_used_by_user_id_fkey" FOREIGN KEY (used_by_user_id) REFERENCES users(id) ON DELETE SET NULL;
ALTER TABLE device_activation_codes ADD CONSTRAINT "device_activation_codes_user_id_fkey" FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;
ALTER TABLE device_activations ADD CONSTRAINT "device_activations_user_id_fkey" FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;
ALTER TABLE devices ADD CONSTRAINT "devices_user_id_fkey" FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;
ALTER TABLE email_job_items ADD CONSTRAINT "email_job_items_job_id_fkey" FOREIGN KEY (job_id) REFERENCES email_jobs(id) ON DELETE CASCADE;
ALTER TABLE import_job_items ADD CONSTRAINT "import_job_items_job_id_fkey" FOREIGN KEY (job_id) REFERENCES import_jobs(id) ON DELETE CASCADE;
ALTER TABLE integration_tokens ADD CONSTRAINT "integration_tokens_user_id_fkey" FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;
ALTER TABLE live_attendance ADD CONSTRAINT "live_attendance_event_id_fkey" FOREIGN KEY (event_id) REFERENCES live_events(id) ON DELETE CASCADE;
ALTER TABLE live_attendance ADD CONSTRAINT "live_attendance_user_id_fkey" FOREIGN KEY (user_id) REFERENCES users(id);
ALTER TABLE live_chat_messages ADD CONSTRAINT "live_chat_messages_event_id_fkey" FOREIGN KEY (event_id) REFERENCES live_events(id) ON DELETE CASCADE;
ALTER TABLE live_chat_messages ADD CONSTRAINT "live_chat_messages_user_id_fkey" FOREIGN KEY (user_id) REFERENCES users(id);
ALTER TABLE live_events ADD CONSTRAINT "live_events_created_by_fkey" FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE CASCADE;
ALTER TABLE live_registrations ADD CONSTRAINT "live_registrations_event_id_fkey" FOREIGN KEY (event_id) REFERENCES live_events(id) ON DELETE CASCADE;
ALTER TABLE live_registrations ADD CONSTRAINT "live_registrations_user_id_fkey" FOREIGN KEY (user_id) REFERENCES users(id);
ALTER TABLE notifications ADD CONSTRAINT "notifications_user_id_fkey" FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;
ALTER TABLE oauth_states ADD CONSTRAINT "oauth_states_user_id_fkey" FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;
ALTER TABLE playlist_videos ADD CONSTRAINT "playlist_videos_playlist_id_fkey" FOREIGN KEY (playlist_id) REFERENCES playlists(id) ON DELETE CASCADE;
ALTER TABLE playlist_videos ADD CONSTRAINT "playlist_videos_video_id_fkey" FOREIGN KEY (video_id) REFERENCES videos(id) ON DELETE CASCADE;
ALTER TABLE playlists ADD CONSTRAINT "playlists_created_by_fkey" FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE SET NULL;
ALTER TABLE playlists ADD CONSTRAINT "playlists_featured_category_id_fkey" FOREIGN KEY (featured_category_id) REFERENCES categories(id) ON DELETE SET NULL;
ALTER TABLE post_likes ADD CONSTRAINT "post_likes_post_id_fkey" FOREIGN KEY (post_id) REFERENCES posts(id) ON DELETE CASCADE;
ALTER TABLE post_likes ADD CONSTRAINT "post_likes_user_id_fkey" FOREIGN KEY (user_id) REFERENCES profiles(user_id) ON DELETE CASCADE;
ALTER TABLE posts ADD CONSTRAINT "posts_author_id_fkey" FOREIGN KEY (author_id) REFERENCES profiles(user_id) ON DELETE CASCADE;
ALTER TABLE profiles ADD CONSTRAINT "profiles_user_id_fkey" FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;
ALTER TABLE reports ADD CONSTRAINT "reports_reporter_id_fkey" FOREIGN KEY (reporter_id) REFERENCES profiles(user_id) ON DELETE CASCADE;
ALTER TABLE subscription_addons ADD CONSTRAINT "subscription_addons_subscr_id_fkey" FOREIGN KEY (subscr_id) REFERENCES subscriptions(id) ON DELETE CASCADE;
ALTER TABLE subscriptions ADD CONSTRAINT "subscriptions_plan_id_fkey" FOREIGN KEY (plan_id) REFERENCES subscription_plans(id) ON DELETE SET NULL;
ALTER TABLE subscriptions ADD CONSTRAINT "subscriptions_user_id_fkey" FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;
ALTER TABLE user_devices ADD CONSTRAINT "user_devices_user_id_fkey" FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;
ALTER TABLE user_playlist_videos ADD CONSTRAINT "user_playlist_videos_added_by_fkey" FOREIGN KEY (added_by) REFERENCES users(id) ON DELETE CASCADE;
ALTER TABLE user_playlist_videos ADD CONSTRAINT "user_playlist_videos_playlist_id_fkey" FOREIGN KEY (playlist_id) REFERENCES user_playlists(id) ON DELETE CASCADE;
ALTER TABLE user_playlist_videos ADD CONSTRAINT "user_playlist_videos_video_id_fkey" FOREIGN KEY (video_id) REFERENCES videos(id) ON DELETE CASCADE;
ALTER TABLE user_playlists ADD CONSTRAINT "user_playlists_created_by_fkey" FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE CASCADE;
ALTER TABLE user_push_tokens ADD CONSTRAINT "user_push_tokens_user_id_fkey" FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;
ALTER TABLE video_views ADD CONSTRAINT "video_views_user_id_fkey" FOREIGN KEY (user_id) REFERENCES users(id);
ALTER TABLE video_views ADD CONSTRAINT "video_views_video_id_fkey" FOREIGN KEY (video_id) REFERENCES videos(id);
ALTER TABLE videos ADD CONSTRAINT "videos_category_id_fkey" FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE SET NULL;
ALTER TABLE videos ADD CONSTRAINT "videos_created_by_fkey" FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE CASCADE;
ALTER TABLE watch_progress ADD CONSTRAINT "watch_progress_video_id_fkey" FOREIGN KEY (video_id) REFERENCES videos(id) ON DELETE CASCADE;

CREATE INDEX analytics_events_created_at_idx ON public.analytics_events USING btree (occurred_at DESC);
CREATE INDEX channel_pages_channel_id_idx ON public.channel_pages USING btree (channel_id);
CREATE UNIQUE INDEX channel_pages_channel_id_slug_lower_uniq ON public.channel_pages USING btree (channel_id, lower(slug));
CREATE UNIQUE INDEX channel_pages_channel_slug_uq ON public.channel_pages USING btree (channel_id, lower(slug));
CREATE INDEX channel_pages_channel_sort_idx ON public.channel_pages USING btree (channel_id, sort_order, id);
CREATE UNIQUE INDEX channel_pages_one_home ON public.channel_pages USING btree (channel_id) WHERE is_home;
CREATE UNIQUE INDEX channel_pages_slug_lower_uniq ON public.channel_pages USING btree (channel_id, lower(slug));
CREATE UNIQUE INDEX channel_pages_slug_unique ON public.channel_pages USING btree (channel_id, lower(page_slug));
CREATE UNIQUE INDEX channels_slug_lower_uniq ON public.channels USING btree (lower(slug));
CREATE UNIQUE INDEX channels_slug_uq ON public.channels USING btree (lower(slug));
CREATE INDEX cloud_imports_conn_key ON public.cloud_imports USING btree (connection_id, key);
CREATE INDEX cms_media_created_idx ON public.cms_media USING btree (created_at DESC, id DESC);
CREATE UNIQUE INDEX cms_media_url_uq ON public.cms_media USING btree (url);
CREATE INDEX cms_page_revisions_page_idx ON public.cms_page_revisions USING btree (page_id, created_at DESC, id DESC);
CREATE UNIQUE INDEX cms_reusable_sections_name_uq ON public.cms_reusable_sections USING btree (lower(btrim(name)));
CREATE INDEX cms_reusable_sections_updated_idx ON public.cms_reusable_sections USING btree (updated_at DESC);
CREATE INDEX email_connections_active_idx ON public.email_connections USING btree (is_active, updated_at DESC);
CREATE INDEX email_job_items_job_idx ON public.email_job_items USING btree (job_id, id);
CREATE INDEX email_jobs_created_at_idx ON public.email_jobs USING btree (created_at DESC);
CREATE INDEX form_submissions_created_idx ON public.form_submissions USING btree (created_at DESC);
CREATE INDEX form_submissions_form_idx ON public.form_submissions USING btree (form_id, created_at DESC);
CREATE INDEX form_submissions_unread_idx ON public.form_submissions USING btree (created_at DESC) WHERE (read_at IS NULL);
CREATE INDEX idx_analytics_events_occurred_at ON public.analytics_events USING btree (occurred_at DESC);
CREATE INDEX idx_analytics_events_type_time ON public.analytics_events USING btree (event_type, occurred_at DESC);
CREATE INDEX idx_analytics_events_user_time ON public.analytics_events USING btree (user_id, occurred_at DESC);
CREATE INDEX idx_analytics_events_video_time ON public.analytics_events USING btree (video_id, occurred_at DESC);
CREATE INDEX idx_calendar_event_exceptions_occ ON public.calendar_event_exceptions USING btree (occurrence_start_at);
CREATE INDEX idx_calendar_event_series_start ON public.calendar_event_series USING btree (start_at);
CREATE INDEX idx_calendar_event_series_until ON public.calendar_event_series USING btree (until_at);
CREATE INDEX idx_calendar_events_start_at ON public.calendar_events USING btree (start_at);
CREATE INDEX idx_calendar_events_type ON public.calendar_events USING btree (type);
CREATE INDEX idx_calendar_series_ex_series_date ON public.calendar_series_exceptions USING btree (series_id, date);
CREATE INDEX idx_calendar_series_start_at ON public.calendar_series USING btree (start_at);
CREATE INDEX idx_calendar_series_until ON public.calendar_series USING btree (((recurrence_json ->> 'until'::text)));
CREATE INDEX idx_categories_owner ON public.categories USING btree (created_by);
CREATE INDEX idx_channel_pages_channel_id ON public.channel_pages USING btree (channel_id);
CREATE INDEX idx_channels_owner_user ON public.channels USING btree (owner_user_id);
CREATE INDEX idx_channels_owner_user_id ON public.channels USING btree (owner_user_id);
CREATE INDEX idx_channels_user_id ON public.channels USING btree (user_id);
CREATE INDEX idx_chat_event ON public.live_chat_messages USING btree (event_id, created_at);
CREATE INDEX idx_comments_parent_id ON public.comments USING btree (parent_id);
CREATE INDEX idx_comments_post_id ON public.community_comments USING btree (post_id, created_at DESC);
CREATE INDEX idx_comments_user_id ON public.community_comments USING btree (user_id);
CREATE INDEX idx_device_activation_expires ON public.device_activation_codes USING btree (expires_at);
CREATE INDEX idx_device_activation_user ON public.device_activation_codes USING btree (user_id);
CREATE INDEX idx_device_links_codes ON public.device_links USING btree (device_code, user_code);
CREATE INDEX idx_device_links_user ON public.device_links USING btree (user_id, status);
CREATE INDEX idx_email_send_log_created ON public.email_send_log USING btree (created_at DESC);
CREATE INDEX idx_facebook_connections_admin_id ON public.facebook_connections USING btree (admin_id);
CREATE INDEX idx_import_job_items_job_id_id ON public.import_job_items USING btree (job_id, id);
CREATE INDEX idx_import_job_items_job_status_id ON public.import_job_items USING btree (job_id, status, id);
CREATE INDEX idx_import_jobs_id_status ON public.import_jobs USING btree (id, status);
CREATE INDEX idx_integration_tokens_user_provider ON public.integration_tokens USING btree (user_id, provider);
CREATE INDEX idx_likes_post_id ON public.community_post_likes USING btree (post_id);
CREATE INDEX idx_live_events_creator ON public.live_events USING btree (created_by);
CREATE INDEX idx_live_events_status ON public.live_events USING btree (status);
CREATE INDEX idx_notifications_user_created ON public.notifications USING btree (user_id, created_at DESC);
CREATE INDEX idx_notifications_user_unread ON public.notifications USING btree (user_id, is_read) WHERE (is_read = false);
CREATE INDEX idx_oauth_states_expires ON public.oauth_states USING btree (expires_at);
CREATE INDEX idx_pages_slug ON public.pages USING btree (slug);
CREATE INDEX idx_pages_status ON public.pages USING btree (status);
CREATE INDEX idx_playlists_featured_category_id ON public.playlists USING btree (featured_category_id);
CREATE INDEX idx_posts_channel ON public.community_posts USING btree (channel_id);
CREATE INDEX idx_posts_created_at ON public.community_posts USING btree (created_at DESC);
CREATE INDEX idx_posts_last_activity ON public.community_posts USING btree (last_activity_at DESC);
CREATE INDEX idx_posts_user_id ON public.community_posts USING btree (user_id);
CREATE INDEX idx_storage_connections_active ON public.storage_connections USING btree (provider, is_active);
CREATE INDEX idx_storage_connections_provider ON public.storage_connections USING btree (provider);
CREATE INDEX idx_subscription_plans_status ON public.subscription_plans USING btree (status);
CREATE INDEX idx_subscriptions_active ON public.subscriptions USING btree (user_id) WHERE (canceled_at IS NULL);
CREATE INDEX idx_subscriptions_plan ON public.subscriptions USING btree (plan_id) WHERE (canceled_at IS NULL);
CREATE INDEX idx_subscriptions_user_id ON public.subscriptions USING btree (user_id);
CREATE INDEX idx_user_devices_user ON public.user_devices USING btree (user_id);
CREATE INDEX idx_user_push_tokens_token ON public.user_push_tokens USING btree (token);
CREATE INDEX idx_user_push_tokens_user_id ON public.user_push_tokens USING btree (user_id);
CREATE INDEX idx_users_email_lower ON public.users USING btree (lower((email)::text));
CREATE UNIQUE INDEX idx_users_email_unique ON public.users USING btree (lower((email)::text));
CREATE INDEX idx_videos_admin_category_id ON public.videos USING btree (category_id);
CREATE INDEX idx_videos_admin_created_at ON public.videos USING btree (created_at DESC);
CREATE INDEX idx_videos_admin_created_by ON public.videos USING btree (created_by);
CREATE INDEX idx_videos_admin_provider_status ON public.videos USING btree (provider, processing_status);
CREATE INDEX idx_videos_admin_published ON public.videos USING btree (is_published);
CREATE INDEX idx_videos_admin_published_at ON public.videos USING btree (published_at DESC);
CREATE INDEX idx_videos_admin_title_lower ON public.videos USING btree (lower((title)::text));
CREATE INDEX idx_videos_admin_updated_at ON public.videos USING btree (updated_at DESC);
CREATE INDEX idx_videos_bunny_stream_status ON public.videos USING btree (provider, processing_status) WHERE (provider = 'bunny_stream'::text);
CREATE INDEX idx_videos_bunny_video_id ON public.videos USING btree (bunny_video_id);
CREATE INDEX idx_videos_metadata_gin ON public.videos USING gin (metadata);
CREATE INDEX idx_videos_metadata_wasabi_key ON public.videos USING btree (((metadata ->> 'wasabi_key'::text)));
CREATE INDEX idx_videos_provider ON public.videos USING btree (provider);
CREATE INDEX idx_videos_provider_key ON public.videos USING btree (provider_key);
CREATE INDEX idx_videos_source_meta_key ON public.videos USING btree (((source_meta ->> 'key'::text)));
CREATE INDEX idx_videos_source_meta_wasabi_key ON public.videos USING btree (((source_meta ->> 'wasabi_key'::text)));
CREATE INDEX idx_videos_video_url ON public.videos USING btree (video_url);
CREATE INDEX idx_videos_wasabi_key ON public.videos USING btree (wasabi_key);
CREATE INDEX idx_wasabi_object_index_prefix_key ON public.wasabi_object_index USING btree (prefix, key);
CREATE INDEX idx_wasabi_object_index_prefix_modified ON public.wasabi_object_index USING btree (prefix, last_modified DESC, key);
CREATE INDEX idx_watch_progress_user_updated ON public.watch_progress USING btree (user_id, updated_at DESC);
CREATE UNIQUE INDEX idx_watch_progress_user_video_unique ON public.watch_progress USING btree (user_id, video_id);
CREATE INDEX idx_watch_progress_video_updated ON public.watch_progress USING btree (video_id, updated_at DESC);
CREATE INDEX idx_watchlist_user ON public.user_watchlist USING btree (user_id, created_at DESC);
CREATE INDEX import_job_items_job_id_id ON public.import_job_items USING btree (job_id, id);
CREATE INDEX import_job_items_job_status_id ON public.import_job_items USING btree (job_id, status, id DESC);
CREATE INDEX ix_import_job_items_job_status ON public.import_job_items USING btree (job_id, status);
CREATE INDEX ix_import_jobs_status ON public.import_jobs USING btree (status);
CREATE INDEX ix_live_chat_event ON public.live_chat_messages USING btree (event_id, created_at);
CREATE INDEX ix_live_events_playback ON public.live_events USING btree (playback_id);
CREATE INDEX ix_live_events_stream_id ON public.live_events USING btree (provider_stream_id);
CREATE INDEX ix_playlist_videos_sort ON public.playlist_videos USING btree (playlist_id, sort_index);
CREATE INDEX ix_playlists_visibility ON public.playlists USING btree (visibility);
CREATE UNIQUE INDEX live_reminders_email_idx ON public.live_reminders USING btree (lower(email));
CREATE INDEX pages_publish_at_idx ON public.pages USING btree (publish_at) WHERE (publish_at IS NOT NULL);
CREATE INDEX site_live_chat_recent_idx ON public.site_live_chat USING btree (created_at DESC) WHERE (deleted_at IS NULL);
CREATE UNIQUE INDEX storage_connections_one_active_per_provider ON public.storage_connections USING btree (provider) WHERE (is_active = true);
CREATE INDEX storage_connections_provider_idx ON public.storage_connections USING btree (provider);
CREATE UNIQUE INDEX subscription_plans_title_unique ON public.subscription_plans USING btree (title);
CREATE UNIQUE INDEX subscriptions_user_id_key ON public.subscriptions USING btree (user_id);
CREATE UNIQUE INDEX uniq_categories_owner_name ON public.categories USING btree (created_by, lower((name)::text));
CREATE INDEX upv_by_playlist ON public.user_playlist_videos USING btree (playlist_id, sort_index, added_at DESC);
CREATE UNIQUE INDEX uq_community_channels_slug ON public.community_channels USING btree (slug);
CREATE UNIQUE INDEX uq_pages_homepage_true ON public.pages USING btree ((
CASE
    WHEN is_homepage THEN 1
    ELSE NULL::integer
END));
CREATE UNIQUE INDEX uq_storage_connections_one_active_per_provider ON public.storage_connections USING btree (provider) WHERE (is_active = true);
CREATE INDEX usage_events_user_metric_month_idx ON public.usage_events USING btree (user_id, metric, created_at DESC);
CREATE INDEX user_playlists_by_owner ON public.user_playlists USING btree (created_by);
CREATE UNIQUE INDEX user_playlists_one_favorites_per_user ON public.user_playlists USING btree (created_by) WHERE (is_favorites = true);
CREATE UNIQUE INDEX users_email_idx ON public.users USING btree (lower((email)::text));
CREATE UNIQUE INDEX users_email_lower_uniq ON public.users USING btree (lower((email)::text));
CREATE UNIQUE INDEX users_single_owner_uq ON public.users USING btree (is_owner) WHERE is_owner;
CREATE UNIQUE INDEX ux_calendar_event_exceptions_series_occ ON public.calendar_event_exceptions USING btree (series_id, occurrence_start_at);
CREATE UNIQUE INDEX ux_storage_connections_provider_active ON public.storage_connections USING btree (provider) WHERE (is_active = true);
CREATE INDEX wasabi_object_index_key_trgm_idx ON public.wasabi_object_index USING gin (key gin_trgm_ops);
CREATE INDEX wasabi_object_index_prefix_lastmod_idx ON public.wasabi_object_index USING btree (prefix, last_modified DESC NULLS LAST);

CREATE OR REPLACE FUNCTION public.bump_comment_count()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
BEGIN
  IF TG_OP = 'INSERT' THEN
    UPDATE public.community_posts
       SET comment_count = comment_count + 1
     WHERE id = NEW.post_id;
    RETURN NEW;
  ELSIF TG_OP = 'DELETE' THEN
    UPDATE public.community_posts
       SET comment_count = GREATEST(comment_count - 1, 0)
     WHERE id = OLD.post_id;
    RETURN OLD;
  END IF;
  RETURN NULL;
END;
$function$
;
CREATE OR REPLACE FUNCTION public.bump_like_count()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
BEGIN
  IF TG_OP = 'INSERT' THEN
    UPDATE public.community_posts
       SET like_count = like_count + 1
     WHERE id = NEW.post_id;
    RETURN NEW;
  ELSIF TG_OP = 'DELETE' THEN
    UPDATE public.community_posts
       SET like_count = GREATEST(like_count - 1, 0)
     WHERE id = OLD.post_id;
    RETURN OLD;
  END IF;
  RETURN NULL;
END;
$function$
;
CREATE OR REPLACE FUNCTION public.touch_post_activity()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
BEGIN
  UPDATE public.community_posts
     SET last_activity_at = now()
   WHERE id = NEW.post_id;
  RETURN NEW;
END;
$function$
;
CREATE OR REPLACE FUNCTION public.create_profile_after_user()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
BEGIN
  INSERT INTO public.profiles (user_id, display_name, role)
  VALUES (NEW.id, ('Member ' || NEW.id)::text, 'member')
  ON CONFLICT (user_id) DO NOTHING;
  RETURN NEW;
END;
$function$
;
CREATE OR REPLACE FUNCTION public.set_posts_updated_at()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
BEGIN
  NEW.updated_at := NOW();
  RETURN NEW;
END;
$function$
;
CREATE OR REPLACE FUNCTION public.set_updated_at()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$function$
;
CREATE OR REPLACE FUNCTION public.ensure_profile_from_users()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
begin
  insert into public.profiles (user_id, display_name)
  values (new.id, 'Member')
  on conflict (user_id) do nothing;
  return new;
end $function$
;
CREATE TRIGGER trg_comment_count_del AFTER DELETE ON public.community_comments FOR EACH ROW EXECUTE FUNCTION bump_comment_count();
CREATE TRIGGER trg_comment_count_ins AFTER INSERT ON public.community_comments FOR EACH ROW EXECUTE FUNCTION bump_comment_count();
CREATE TRIGGER trg_create_profile_after_user AFTER INSERT ON public.users FOR EACH ROW EXECUTE FUNCTION create_profile_after_user();
CREATE TRIGGER trg_like_count_del AFTER DELETE ON public.community_post_likes FOR EACH ROW EXECUTE FUNCTION bump_like_count();
CREATE TRIGGER trg_like_count_ins AFTER INSERT ON public.community_post_likes FOR EACH ROW EXECUTE FUNCTION bump_like_count();
CREATE TRIGGER trg_pages_updated_at BEFORE UPDATE ON public.pages FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER trg_posts_touch BEFORE UPDATE ON public.community_posts FOR EACH ROW EXECUTE FUNCTION set_posts_updated_at();
CREATE TRIGGER trg_touch_post_activity AFTER INSERT ON public.community_comments FOR EACH ROW EXECUTE FUNCTION touch_post_activity();
CREATE TRIGGER trg_upt_updated BEFORE UPDATE ON public.user_push_tokens FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER trg_users_ensure_profile AFTER INSERT ON public.users FOR EACH ROW EXECUTE FUNCTION ensure_profile_from_users();
CREATE TRIGGER trg_integration_tokens_updated BEFORE UPDATE ON public.integration_tokens FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER trg_storage_connections_updated_at BEFORE UPDATE ON public.storage_connections FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER trg_import_jobs_updated_at BEFORE UPDATE ON public.import_jobs FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER trg_import_job_items_updated_at BEFORE UPDATE ON public.import_job_items FOR EACH ROW EXECUTE FUNCTION set_updated_at();
