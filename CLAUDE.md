# Laminitas Project Guidelines

## Database Migrations

### Rule 1: Never Edit Applied Migrations
- Migration files that have been applied to the database are immutable
- Do NOT modify files in `supabase/migrations/` that have already been run
- This maintains the integrity of the migration history and prevents unexpected behavior

### Rule 2: Always Create New Migrations for Changes
- When database schema changes are needed, create a NEW migration file
- Do not append changes to existing migrations
- New migrations will be applied sequentially by Supabase

### Rule 3: Use Current System Timestamp for New Migrations
- Migration filenames must follow the pattern: `YYYYMMDDHHMMSS_description.sql`
- Always grab the current timestamp from the system using:
  ```bash
  date +%Y%m%d%H%M%S
  ```
- This ensures migrations are ordered correctly and prevents conflicts
- Example:
  ```bash
  TIMESTAMP=$(date +%Y%m%d%H%M%S)
  echo "supabase/migrations/${TIMESTAMP}_migration_description.sql"
  ```

## Workflow

When making database schema changes:
1. Check if changes can go in a new migration
2. Get timestamp: `date +%Y%m%d%H%M%S`
3. Create file: `supabase/migrations/[TIMESTAMP]_description.sql`
4. Apply to Supabase via Dashboard → SQL Editor
5. Commit both the migration file and any code changes that depend on it
