-- ADR-ENV-22: Add 'can_call' availability state ("تقدري ترني عليّ" / "تقدر ترن عليّ")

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
     AND pg_get_constraintdef(c.oid) LIKE '%availability_id%';

  IF v_constraint IS NOT NULL THEN
    EXECUTE format('ALTER TABLE public.user_statuses DROP CONSTRAINT %I', v_constraint);
  END IF;
END $$;

ALTER TABLE public.user_statuses
  ADD CONSTRAINT user_statuses_availability_id_check
  CHECK (
    availability_id IN (
      'available',
      'can_call',
      'reply_later',
      'do_not_disturb'
    )
  );
