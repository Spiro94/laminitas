-- Migration: 20260508050607_initial_schema.sql
-- Creates all tables for Laminitas Phase 1
-- Shared albums: one album (e.g., 2026 Panini World Cup) can be owned by multiple users
-- Album-level sticker inventory with individual copy ownership tracking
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
-- 1028 total: 48 teams × 20 stickers + 68 special stickers.
-- Read-only for users; no RLS needed (public reference data).
-- ============================================================
CREATE TABLE IF NOT EXISTS stickers (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  number      TEXT NOT NULL UNIQUE,   -- e.g. 'ARG1', 'ARG2', 'S001'
  player_name TEXT NOT NULL,          -- Player name or description
  team        TEXT NOT NULL,          -- 'ARG', 'BRA', 'USA', ..., 'Special'
  position    TEXT,                   -- 'Forward', 'Midfielder', 'Defender', 'Goalkeeper', 'N/A'
  rarity      TEXT NOT NULL DEFAULT 'common', -- 'common', 'special', 'limited'
  page_order  INTEGER NOT NULL DEFAULT 0,     -- Sort order within the album
  created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ============================================================
-- albums table
-- Shared album definitions (e.g., "2026 Panini World Cup").
-- One album can be owned by multiple users via user_albums.
-- ============================================================
CREATE TABLE IF NOT EXISTS albums (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  album_type  TEXT NOT NULL UNIQUE DEFAULT '2026_panini_world_cup',
  name        TEXT NOT NULL DEFAULT '2026 FIFA World Cup',
  description TEXT,
  total_stickers INTEGER NOT NULL DEFAULT 1028,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ============================================================
-- user_albums table
-- Junction table: tracks which users own which albums.
-- Multiple users can own the same album.
-- ============================================================
CREATE TABLE IF NOT EXISTS user_albums (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id     UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  album_id    UUID NOT NULL REFERENCES albums(id) ON DELETE CASCADE,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE(user_id, album_id)  -- One ownership record per user-album pair
);

-- ============================================================
-- album_stickers table
-- Shared inventory: tracks total copies of each sticker per album.
-- One row per sticker per album (album-level aggregate).
-- Individual copies tracked separately in sticker_copies.
-- ============================================================
CREATE TABLE IF NOT EXISTS album_stickers (
  id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  album_id         UUID NOT NULL REFERENCES albums(id) ON DELETE CASCADE,
  sticker_id       UUID NOT NULL REFERENCES stickers(id) ON DELETE RESTRICT,
  total_owned_count INTEGER NOT NULL DEFAULT 0 CHECK (total_owned_count >= 0),
  notes            TEXT,  -- Album-level notes about this sticker
  created_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE(album_id, sticker_id)  -- One row per sticker per album
);

-- ============================================================
-- sticker_copies table
-- Individual copy ownership: tracks each physical copy and which user owns it.
-- Each row = one physical copy in the album.
-- For example: album_1 has 8 copies of sticker_1:
--   - copies 1-3 owned by user_a
--   - copies 4-8 owned by user_b
-- ============================================================
CREATE TABLE IF NOT EXISTS sticker_copies (
  id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  album_sticker_id  UUID NOT NULL REFERENCES album_stickers(id) ON DELETE CASCADE,
  owner_user_id     UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  condition         TEXT NOT NULL DEFAULT 'unspecified',  -- 'mint', 'near-mint', 'good', 'fair', 'poor', 'unspecified'
  notes             TEXT,  -- Condition notes, location, etc.
  acquired_date     DATE,
  created_at        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at        TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ============================================================
-- Indexes for common query patterns
-- ============================================================
CREATE INDEX IF NOT EXISTS idx_user_albums_user_id ON user_albums(user_id);
CREATE INDEX IF NOT EXISTS idx_user_albums_album_id ON user_albums(album_id);
CREATE INDEX IF NOT EXISTS idx_album_stickers_album_id ON album_stickers(album_id);
CREATE INDEX IF NOT EXISTS idx_album_stickers_sticker_id ON album_stickers(sticker_id);
CREATE INDEX IF NOT EXISTS idx_sticker_copies_album_sticker_id ON sticker_copies(album_sticker_id);
CREATE INDEX IF NOT EXISTS idx_sticker_copies_owner_user_id ON sticker_copies(owner_user_id);
CREATE INDEX IF NOT EXISTS idx_sticker_copies_owner_album ON sticker_copies(owner_user_id, album_sticker_id);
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

-- ============================================================
-- Trigger: auto-add default album for new user
-- When a user is created, add them to the 2026 Panini album
-- ============================================================
CREATE OR REPLACE FUNCTION add_user_to_default_album()
RETURNS TRIGGER AS $$
DECLARE
  default_album_id UUID;
BEGIN
  -- Get or create the 2026 Panini World Cup album
  SELECT id INTO default_album_id FROM albums WHERE album_type = '2026_panini_world_cup' LIMIT 1;

  IF default_album_id IS NULL THEN
    INSERT INTO albums (album_type, name, description, total_stickers)
    VALUES ('2026_panini_world_cup', '2026 FIFA World Cup', 'Panini 2026 FIFA World Cup sticker album', 1028)
    RETURNING id INTO default_album_id;
  END IF;

  -- Add user to album
  INSERT INTO user_albums (user_id, album_id)
  VALUES (NEW.id, default_album_id)
  ON CONFLICT (user_id, album_id) DO NOTHING;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS on_user_added_to_default_album ON profiles;
CREATE TRIGGER on_user_added_to_default_album
  AFTER INSERT ON profiles
  FOR EACH ROW EXECUTE FUNCTION add_user_to_default_album();

-- ============================================================
-- Trigger: auto-update album_stickers.total_owned_count
-- When a sticker_copy is added/deleted, update the album aggregate
-- ============================================================
CREATE OR REPLACE FUNCTION update_album_sticker_count()
RETURNS TRIGGER AS $$
BEGIN
  UPDATE album_stickers
  SET total_owned_count = (
    SELECT COUNT(*) FROM sticker_copies
    WHERE album_sticker_id = NEW.album_sticker_id
  ),
  updated_at = NOW()
  WHERE id = NEW.album_sticker_id;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS on_sticker_copy_inserted ON sticker_copies;
CREATE TRIGGER on_sticker_copy_inserted
  AFTER INSERT ON sticker_copies
  FOR EACH ROW EXECUTE FUNCTION update_album_sticker_count();

DROP TRIGGER IF EXISTS on_sticker_copy_deleted ON sticker_copies;
CREATE TRIGGER on_sticker_copy_deleted
  AFTER DELETE ON sticker_copies
  FOR EACH ROW EXECUTE FUNCTION update_album_sticker_count();
