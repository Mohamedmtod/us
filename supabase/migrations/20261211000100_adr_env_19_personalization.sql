-- ADR-ENV-19: Extended personal activities ('coding', 'homework') and
-- independent per-garment outfit colors stored cleanly on public.profiles.

DO $$
DECLARE
  v_constraint TEXT;
BEGIN
  SELECT c.conname
    INTO v_constraint
    FROM pg_constraint c
    JOIN pg_class t ON t.oid = c.conrelid
    JOIN pg_namespace n ON n.oid = t.relnamespace
   WHERE n.nspname = 'public'
     AND t.relname = 'user_statuses'
     AND c.contype = 'c'
     AND pg_get_constraintdef(c.oid) LIKE '%activity_id%';

  IF v_constraint IS NOT NULL THEN
    EXECUTE format('ALTER TABLE public.user_statuses DROP CONSTRAINT %I', v_constraint);
  END IF;
END $$;

ALTER TABLE public.user_statuses
  ADD CONSTRAINT user_statuses_activity_id_check
  CHECK (
    activity_id IN (
      'studying',
      'at_work',
      'working',
      'coding',
      'homework',
      'break',
      'sleeping',
      'relaxing'
    )
  );

ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS outfit_color_hex TEXT NULL
    CHECK (outfit_color_hex IS NULL OR outfit_color_hex ~ '^#[0-9A-Fa-f]{6}$'),
  ADD COLUMN IF NOT EXISTS outfit_secondary_hex TEXT NULL
    CHECK (outfit_secondary_hex IS NULL OR outfit_secondary_hex ~ '^#[0-9A-Fa-f]{6}$'),
  ADD COLUMN IF NOT EXISTS outfit_tertiary_hex TEXT NULL
    CHECK (outfit_tertiary_hex IS NULL OR outfit_tertiary_hex ~ '^#[0-9A-Fa-f]{6}$');
