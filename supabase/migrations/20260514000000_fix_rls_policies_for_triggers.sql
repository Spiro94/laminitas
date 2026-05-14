-- Migration: 20260514000000_fix_rls_policies_for_triggers.sql
-- Fixes RLS policies to allow trigger functions to insert into profiles and user_albums
-- Problem: Triggers run with auth.uid() = NULL, blocking inserts with auth.uid() = id policies
-- Solution: Update policies to allow auth.uid() IS NULL OR auth.uid() = id

-- ============================================================
-- Fix profiles table INSERT policy
-- Allow inserts when auth.uid() is NULL (trigger context) or when auth.uid() = id
-- ============================================================
DROP POLICY IF EXISTS "Users can insert their own profile" ON profiles;
CREATE POLICY "Users can insert their own profile"
  ON profiles FOR INSERT
  WITH CHECK (auth.uid() IS NULL OR auth.uid() = id);

-- ============================================================
-- Fix user_albums table INSERT policy
-- Allow inserts when auth.uid() is NULL (trigger context) or when auth.uid() = user_id
-- ============================================================
DROP POLICY IF EXISTS "Users can join albums (create membership)" ON user_albums;
CREATE POLICY "Users can join albums (create membership)"
  ON user_albums FOR INSERT
  WITH CHECK (auth.uid() IS NULL OR auth.uid() = user_id);
