-- Migration: 20260508050608_rls_policies.sql
-- Enable Row-Level Security (RLS) and create policies for Laminitas Phase 1
-- Policies ensure users can only access their own data within shared albums

-- ============================================================
-- Enable RLS on all tables
-- ============================================================
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_albums ENABLE ROW LEVEL SECURITY;
ALTER TABLE album_stickers ENABLE ROW LEVEL SECURITY;
ALTER TABLE sticker_copies ENABLE ROW LEVEL SECURITY;
-- Note: stickers table does NOT have RLS (read-only reference data)
-- Note: albums table does NOT have RLS (shared reference data)

-- ============================================================
-- profiles table policies
-- Users can only read/update their own profile
-- ============================================================
CREATE POLICY "Users can view their own profile"
  ON profiles FOR SELECT
  USING (auth.uid() = id);

CREATE POLICY "Users can update their own profile"
  ON profiles FOR UPDATE
  USING (auth.uid() = id)
  WITH CHECK (auth.uid() = id);

CREATE POLICY "Users can insert their own profile"
  ON profiles FOR INSERT
  WITH CHECK (auth.uid() = id);

-- ============================================================
-- user_albums table policies
-- Users can only read/write their own album ownership records
-- ============================================================
CREATE POLICY "Users can view their own album memberships"
  ON user_albums FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can join albums (create membership)"
  ON user_albums FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can remove their own album memberships"
  ON user_albums FOR DELETE
  USING (auth.uid() = user_id);

-- ============================================================
-- album_stickers table policies
-- All users in an album can see that album's sticker inventory
-- ============================================================
CREATE POLICY "Users can view sticker inventory for albums they own"
  ON album_stickers FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM user_albums
      WHERE user_albums.album_id = album_stickers.album_id
      AND user_albums.user_id = auth.uid()
    )
  );

-- ============================================================
-- sticker_copies table policies
-- Users can only see/manage copies they own
-- ============================================================
CREATE POLICY "Users can view their own sticker copies"
  ON sticker_copies FOR SELECT
  USING (auth.uid() = owner_user_id);

CREATE POLICY "Users can add sticker copies to their albums"
  ON sticker_copies FOR INSERT
  WITH CHECK (
    auth.uid() = owner_user_id
    AND EXISTS (
      SELECT 1 FROM user_albums
      WHERE user_albums.user_id = auth.uid()
      AND user_albums.album_id = (
        SELECT album_id FROM album_stickers
        WHERE id = sticker_copies.album_sticker_id
      )
    )
  );

CREATE POLICY "Users can update their own sticker copies"
  ON sticker_copies FOR UPDATE
  USING (auth.uid() = owner_user_id)
  WITH CHECK (auth.uid() = owner_user_id);

CREATE POLICY "Users can delete their own sticker copies"
  ON sticker_copies FOR DELETE
  USING (auth.uid() = owner_user_id);

-- ============================================================
-- stickers table — NO RLS (read-only reference data)
-- All users can read all stickers
-- Only Supabase admins can modify
-- ============================================================

-- ============================================================
-- albums table — NO RLS (shared reference data)
-- All users can read all albums
-- Only Supabase admins can modify
-- ============================================================
