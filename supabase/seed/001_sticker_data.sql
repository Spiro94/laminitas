-- Seed: 001_sticker_data.sql
-- Panini 2026 FIFA World Cup sticker catalog
-- 48 teams × 20 stickers + 68 special = 1028 total stickers
-- Player names are placeholders; update with real data post-seed.

TRUNCATE TABLE stickers RESTART IDENTITY CASCADE;

DO $$
DECLARE
  teams TEXT[] := ARRAY[
    'ARG','AUS','BEL','BOL','BRA','CMR','CAN','CHI','COL','CRC',
    'CRO','CUB','CUR','DEN','ECU','ENG','ESP','FRA','GER','GHA',
    'GUA','HND','IRN','JAM','JPN','KOR','MAR','MEX','NED','PAN',
    'PAR','PER','POL','POR','QAT','SAU','SEN','SLV','SRB','SUI',
    'TRI','TUN','URU','USA','VEN','WAL','AND','SCO'
  ];
  positions TEXT[] := ARRAY[
    'Goalkeeper',
    'Defender','Defender','Defender','Defender',
    'Midfielder','Midfielder','Midfielder','Midfielder','Midfielder','Midfielder',
    'Forward','Forward','Forward','Forward','Forward','Forward','Forward',
    'Team Photo','Team Badge'
  ];
  t TEXT;
  i INTEGER;
  page_num INTEGER := 0;
BEGIN
  FOREACH t IN ARRAY teams LOOP
    page_num := page_num + 1;
    FOR i IN 1..20 LOOP
      INSERT INTO stickers (number, player_name, team, position, rarity, page_order)
      VALUES (
        t || i::TEXT,
        '[' || t || '] Player ' || i::TEXT,
        t,
        positions[i],
        'common',
        (page_num - 1) * 20 + i
      );
    END LOOP;
  END LOOP;

  -- 68 special stickers
  FOR i IN 1..68 LOOP
    INSERT INTO stickers (number, player_name, team, position, rarity, page_order)
    VALUES (
      'S' || LPAD(i::TEXT, 3, '0'),
      'Special Sticker ' || i::TEXT,
      'Special',
      'N/A',
      'special',
      960 + i
    );
  END LOOP;
END $$;

-- Verify row count (should be 1028)
SELECT COUNT(*) AS total_stickers FROM stickers;
SELECT team, COUNT(*) AS count FROM stickers GROUP BY team ORDER BY team;
