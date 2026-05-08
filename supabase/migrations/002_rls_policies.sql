-- Migration: 002_rls_policies.sql
-- Enables Row-Level Security on user-owned tables.
-- stickers table is deliberately excluded (public reference data).
-- Run AFTER 001_initial_schema.sql

-- ============================================================
-- profiles: users can only read/update their own profile
-- ============================================================
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view own profile"
  ON profiles FOR SELECT
  USING (auth.uid() = id);

CREATE POLICY "Users can update own profile"
  ON profiles FOR UPDATE
  USING (auth.uid() = id)
  WITH CHECK (auth.uid() = id);

CREATE POLICY "Users can insert own profile"
  ON profiles FOR INSERT
  WITH CHECK (auth.uid() = id);

-- ============================================================
-- albums: users can only access their own albums
-- ============================================================
ALTER TABLE albums ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view own albums"
  ON albums FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can create own albums"
  ON albums FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own albums"
  ON albums FOR UPDATE
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete own albums"
  ON albums FOR DELETE
  USING (auth.uid() = user_id);

-- ============================================================
-- user_stickers: users can only access their own sticker records
-- ============================================================
ALTER TABLE user_stickers ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view own stickers"
  ON user_stickers FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can add own stickers"
  ON user_stickers FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own stickers"
  ON user_stickers FOR UPDATE
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete own stickers"
  ON user_stickers FOR DELETE
  USING (auth.uid() = user_id);

-- stickers table: NO RLS — public reference data readable by anyone
-- (unauthenticated users can browse sticker catalog; only writes need protection)
GRANT SELECT ON stickers TO anon;
GRANT SELECT ON stickers TO authenticated;
