-- Migration: 001_initial_schema.sql
-- Creates all tables for Laminitas Phase 1
-- Run in Supabase SQL Editor (Dashboard -> SQL Editor -> New query)

-- ============================================================
-- profiles table
-- Extends auth.users with display name and timestamps.
-- Automatically created on first login via trigger.
-- ============================================================
CREATE TABLE IF NOT EXISTS profiles (
  id         UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  display_name TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ============================================================
-- stickers table
-- Reference data: Panini 2026 FIFA World Cup sticker catalog.
-- 980 total: 48 teams × 20 stickers + 68 special stickers.
-- Read-only for users; no RLS needed (public reference data).
-- ============================================================
CREATE TABLE IF NOT EXISTS stickers (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  number      TEXT NOT NULL UNIQUE,   -- e.g. 'ARG1', 'ARG2', 'S001'
  player_name TEXT NOT NULL,          -- Player name or description
  team        TEXT NOT NULL,          -- 'ARG', 'BRA', 'USA', 'Special'
  position    TEXT,                   -- 'Forward', 'Midfielder', 'Defender', 'Goalkeeper', 'N/A'
  rarity      TEXT NOT NULL DEFAULT 'common', -- 'common', 'special', 'limited'
  page_order  INTEGER NOT NULL DEFAULT 0,     -- Sort order within the album
  created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ============================================================
-- albums table
-- One album per user (Phase 1: only "2026 Panini World Cup").
-- user_id is FK to auth.users (not profiles — avoids join).
-- ============================================================
CREATE TABLE IF NOT EXISTS albums (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id     UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  album_type  TEXT NOT NULL DEFAULT '2026_panini_world_cup',
  name        TEXT NOT NULL DEFAULT '2026 FIFA World Cup',
  created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE(user_id, album_type)  -- One album of each type per user
);

-- ============================================================
-- user_stickers table
-- Records which stickers a user owns and how many copies.
-- owned_count >= 1 means they have it; > 1 means duplicates.
-- ============================================================
CREATE TABLE IF NOT EXISTS user_stickers (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id     UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  album_id    UUID NOT NULL REFERENCES albums(id) ON DELETE CASCADE,
  sticker_id  UUID NOT NULL REFERENCES stickers(id) ON DELETE RESTRICT,
  owned_count INTEGER NOT NULL DEFAULT 1 CHECK (owned_count >= 1),
  notes       TEXT,  -- Optional condition notes (e.g., 'mint', 'good')
  created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE(user_id, sticker_id, album_id)  -- One row per sticker per album
);

-- ============================================================
-- Indexes for common query patterns
-- ============================================================
CREATE INDEX IF NOT EXISTS idx_albums_user_id ON albums(user_id);
CREATE INDEX IF NOT EXISTS idx_user_stickers_user_id ON user_stickers(user_id);
CREATE INDEX IF NOT EXISTS idx_user_stickers_album_id ON user_stickers(album_id);
CREATE INDEX IF NOT EXISTS idx_stickers_team ON stickers(team);
CREATE INDEX IF NOT EXISTS idx_stickers_number ON stickers(number);

-- ============================================================
-- Trigger: auto-create profile on new user signup
-- ============================================================
CREATE OR REPLACE FUNCTION handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO profiles (id, display_name)
  VALUES (NEW.id, NEW.email)
  ON CONFLICT (id) DO NOTHING;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION handle_new_user();
