-- Migration: 20260526162200_enable_albums_rls.sql
-- Enable Row-Level Security (RLS) on the albums table and add policies

-- ============================================================
-- Enable RLS on albums table
-- ============================================================
ALTER TABLE albums ENABLE ROW LEVEL SECURITY;

-- ============================================================
-- albums table policies
-- ============================================================

-- Allow authenticated users to view all albums (needed for joining via invite code)
CREATE POLICY "Authenticated users can view all albums"
  ON albums FOR SELECT
  TO authenticated
  USING (true);

-- Allow authenticated users to create new albums
CREATE POLICY "Authenticated users can create albums"
  ON albums FOR INSERT
  TO authenticated
  WITH CHECK (true);
