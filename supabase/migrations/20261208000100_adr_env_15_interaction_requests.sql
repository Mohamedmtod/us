-- ADR-ENV-15: Interaction Request Lifecycle (public.interactions extension)
-- Adds status, responded_at, and nullable variant ('cheek' | 'head' for kiss).
-- Enforces receiver-only, one-time, 24h-bounded responses via BEFORE UPDATE trigger.

ALTER TABLE public.interactions
  ADD COLUMN status TEXT NOT NULL DEFAULT 'sent'
    CHECK (status IN ('sent', 'accepted', 'rejected')),
  ADD COLUMN responded_at TIMESTAMPTZ NULL,
  ADD COLUMN variant TEXT NULL
    CHECK (variant IS NULL OR (interaction_type = 'kiss'
           AND variant IN ('cheek', 'head')));

ALTER TABLE public.interactions
  ADD CONSTRAINT interactions_responded_pair CHECK (
    (status = 'sent' AND responded_at IS NULL)
    OR (status <> 'sent' AND responded_at IS NOT NULL)
  );

CREATE INDEX idx_interactions_pending
  ON public.interactions (receiver_id, created_at DESC)
  WHERE status = 'sent';

CREATE OR REPLACE FUNCTION public.enforce_interaction_respond_only()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  IF NEW.sender_id <> OLD.sender_id
     OR NEW.receiver_id <> OLD.receiver_id
     OR NEW.couple_id <> OLD.couple_id
     OR NEW.interaction_type <> OLD.interaction_type
     OR NEW.created_at <> OLD.created_at
     OR NEW.variant IS DISTINCT FROM OLD.variant THEN
    RAISE EXCEPTION 'interactions: immutable columns' USING ERRCODE = 'P0001';
  END IF;

  IF OLD.status <> 'sent' AND NEW.status IS DISTINCT FROM OLD.status THEN
    RAISE EXCEPTION 'interactions: already responded' USING ERRCODE = 'P0001';
  END IF;

  IF OLD.status = 'sent' AND NEW.status <> 'sent' THEN
    IF OLD.interaction_type NOT IN ('kiss', 'hug') THEN
      RAISE EXCEPTION 'interactions: type not requestable' USING ERRCODE = 'P0001';
    END IF;
    IF OLD.created_at < now() - interval '24 hours' THEN
      RAISE EXCEPTION 'interactions: request expired' USING ERRCODE = 'P0001';
    END IF;
    NEW.responded_at := now();
  END IF;

  IF OLD.responded_at IS NOT NULL
     AND NEW.responded_at IS DISTINCT FROM OLD.responded_at THEN
    RAISE EXCEPTION 'interactions: responded_at is write-once' USING ERRCODE = 'P0001';
  END IF;

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_enforce_interaction_respond_only ON public.interactions;
CREATE TRIGGER trg_enforce_interaction_respond_only
  BEFORE UPDATE ON public.interactions
  FOR EACH ROW
  EXECUTE FUNCTION public.enforce_interaction_respond_only();

-- Daily cleanup of expired unresponded 'sent' requests older than 30 days.
-- Gracefully skipped if pg_cron is not available on the current tier.
DO $$
BEGIN
  CREATE EXTENSION IF NOT EXISTS pg_cron;
  PERFORM cron.schedule(
    'interactions_sent_retention',
    '15 3 * * *',
    $job$DELETE FROM public.interactions WHERE status = 'sent' AND created_at < now() - interval '30 days';$job$
  );
EXCEPTION WHEN OTHERS THEN
  NULL;
END;
$$;
