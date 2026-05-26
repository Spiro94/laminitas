-- Migration: 20260515000001_trading_engine_schema.sql
-- Tables for the trading engine

-- ============================================================
-- trades table
-- Represents a trade between two users across different albums
-- ============================================================
CREATE TABLE IF NOT EXISTS trades (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  initiator_id    UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  receiver_id     UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  initiator_album_id UUID NOT NULL REFERENCES albums(id),
  receiver_album_id  UUID REFERENCES albums(id),
  status          TEXT NOT NULL DEFAULT 'pending', -- 'pending', 'confirmed', 'cancelled', 'completed'
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ============================================================
-- trade_items table
-- Stickers included in a trade
-- ============================================================
CREATE TABLE IF NOT EXISTS trade_items (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  trade_id        UUID NOT NULL REFERENCES trades(id) ON DELETE CASCADE,
  user_id         UUID NOT NULL REFERENCES auth.users(id), -- Who is giving this sticker
  sticker_id      UUID NOT NULL REFERENCES stickers(id),
  count           INTEGER NOT NULL DEFAULT 1 CHECK (count >= 1),
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Index for faster trade lookup
CREATE INDEX IF NOT EXISTS idx_trades_initiator ON trades(initiator_id);
CREATE INDEX IF NOT EXISTS idx_trades_receiver ON trades(receiver_id);
CREATE INDEX IF NOT EXISTS idx_trade_items_trade ON trade_items(trade_id);
