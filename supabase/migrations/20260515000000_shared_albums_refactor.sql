-- Migration: 20260515000000_shared_albums_refactor.sql
-- Refactor albums table and triggers for shared albums support

-- 1. Remove the auto-add trigger and function
DROP TRIGGER IF EXISTS on_user_added_to_default_album ON profiles;
DROP FUNCTION IF EXISTS add_user_to_default_album();

-- 2. Remove the UNIQUE constraint on album_type
ALTER TABLE albums DROP CONSTRAINT IF EXISTS albums_album_type_key;

-- 3. Add invite_code column to albums
ALTER TABLE albums ADD COLUMN IF NOT EXISTS invite_code TEXT UNIQUE;

-- 4. Create an index for invite_code for faster lookup during "Join"
CREATE INDEX IF NOT EXISTS idx_albums_invite_code ON albums(invite_code);

-- 5. Create album_stickers table if it doesn't exist (shared inventory)
CREATE TABLE IF NOT EXISTS album_stickers (
  id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  album_id         UUID NOT NULL REFERENCES albums(id) ON DELETE CASCADE,
  sticker_id       UUID NOT NULL REFERENCES stickers(id) ON DELETE RESTRICT,
  total_owned_count INTEGER NOT NULL DEFAULT 0 CHECK (total_owned_count >= 0),
  notes            TEXT,
  created_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE(album_id, sticker_id)
);

-- 6. Create sticker_copies table (individual ownership)
CREATE TABLE IF NOT EXISTS sticker_copies (
  id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  album_sticker_id  UUID NOT NULL REFERENCES album_stickers(id) ON DELETE CASCADE,
  owner_user_id     UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  condition         TEXT NOT NULL DEFAULT 'unspecified',
  notes             TEXT,
  acquired_date     DATE,
  created_at        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at        TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 7. Create user_albums junction table
CREATE TABLE IF NOT EXISTS user_albums (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id     UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  album_id    UUID NOT NULL REFERENCES albums(id) ON DELETE CASCADE,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE(user_id, album_id)
);

-- 8. Trigger to maintain total_owned_count in album_stickers
CREATE OR REPLACE FUNCTION update_album_sticker_count()
RETURNS TRIGGER AS $$
BEGIN
  IF (TG_OP = 'INSERT' OR TG_OP = 'UPDATE') THEN
    UPDATE album_stickers
    SET total_owned_count = (
      SELECT COUNT(*) FROM sticker_copies
      WHERE album_sticker_id = NEW.album_sticker_id
    ),
    updated_at = NOW()
    WHERE id = NEW.album_sticker_id;
    RETURN NEW;
  ELSIF (TG_OP = 'DELETE') THEN
    UPDATE album_stickers
    SET total_owned_count = (
      SELECT COUNT(*) FROM sticker_copies
      WHERE album_sticker_id = OLD.album_sticker_id
    ),
    updated_at = NOW()
    WHERE id = OLD.album_sticker_id;
    RETURN OLD;
  END IF;
  RETURN NULL;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS on_sticker_copy_changed ON sticker_copies;
CREATE TRIGGER on_sticker_copy_changed
  AFTER INSERT OR UPDATE OR DELETE ON sticker_copies
  FOR EACH ROW EXECUTE FUNCTION update_album_sticker_count();
