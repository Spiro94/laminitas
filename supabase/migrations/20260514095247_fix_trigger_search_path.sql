-- Migration: 20260514095247_fix_trigger_search_path.sql
-- Fixes trigger functions to resolve public schema tables via explicit search_path
-- Problem: Triggers fired from auth.users (inside auth schema) cannot find
--          unqualified table names like 'profiles', 'albums', 'user_albums'
--          causing "Database error saving new user" (HTTP 500)
-- Solution: Add SET search_path = public to all trigger functions
--           and use fully qualified public.tablename references

-- ============================================================
-- Fix: handle_new_user() trigger function
-- Auto-creates profile when auth user is created
-- ============================================================
CREATE OR REPLACE FUNCTION handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, display_name)
  VALUES (NEW.id, NEW.email)
  ON CONFLICT (id) DO NOTHING;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

-- ============================================================
-- Fix: add_user_to_default_album() trigger function
-- Auto-adds user to 2026 Panini album when profile is created
-- ============================================================
CREATE OR REPLACE FUNCTION add_user_to_default_album()
RETURNS TRIGGER AS $$
DECLARE
  default_album_id UUID;
BEGIN
  -- Get or create the 2026 Panini World Cup album
  SELECT id INTO default_album_id
  FROM public.albums
  WHERE album_type = '2026_panini_world_cup'
  LIMIT 1;

  IF default_album_id IS NULL THEN
    INSERT INTO public.albums (album_type, name, description, total_stickers)
    VALUES ('2026_panini_world_cup', '2026 FIFA World Cup', 'Panini 2026 FIFA World Cup sticker album', 1028)
    RETURNING id INTO default_album_id;
  END IF;

  -- Add user to album
  INSERT INTO public.user_albums (user_id, album_id)
  VALUES (NEW.id, default_album_id)
  ON CONFLICT (user_id, album_id) DO NOTHING;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

-- ============================================================
-- Fix: update_album_sticker_count() trigger function
-- Updates album_stickers.total_owned_count when copies are added/removed
-- ============================================================
CREATE OR REPLACE FUNCTION update_album_sticker_count()
RETURNS TRIGGER AS $$
BEGIN
  UPDATE public.album_stickers
  SET total_owned_count = (
    SELECT COUNT(*) FROM public.sticker_copies
    WHERE album_sticker_id = NEW.album_sticker_id
  ),
  updated_at = NOW()
  WHERE id = NEW.album_sticker_id;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;
