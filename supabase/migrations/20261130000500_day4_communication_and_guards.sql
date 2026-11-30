-- Between Us — Day 4: First-Open Welcome Guard + Rate Limiting on messages/interactions

-- 1. Enforce that ONLY member_two can set member_two_welcome_seen_at,
--    and once set it is immutable (replays never overwrite the first-seen timestamp).
CREATE OR REPLACE FUNCTION public.protect_couples_immutable_columns()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  -- Allow privileged migrations/service roles (NOT arbitrary SECURITY DEFINER bypasses
  -- unless done inside mark_welcome_seen which preserves COALESCE)
  IF current_user IN ('postgres', 'supabase_admin', 'service_role') THEN
    RETURN NEW;
  END IF;

  IF NEW.id IS DISTINCT FROM OLD.id
     OR NEW.member_one IS DISTINCT FROM OLD.member_one
     OR NEW.member_two IS DISTINCT FROM OLD.member_two
     OR NEW.invite_code IS DISTINCT FROM OLD.invite_code
     OR NEW.invite_expires_at IS DISTINCT FROM OLD.invite_expires_at
     OR NEW.welcome_message IS DISTINCT FROM OLD.welcome_message
     OR NEW.created_at IS DISTINCT FROM OLD.created_at THEN
    RAISE EXCEPTION 'Direct modification of protected couple fields is not allowed';
  END IF;

  -- Only member_two may set member_two_welcome_seen_at, and only once
  IF NEW.member_two_welcome_seen_at IS DISTINCT FROM OLD.member_two_welcome_seen_at THEN
    IF auth.uid() IS DISTINCT FROM OLD.member_two THEN
      RAISE EXCEPTION 'Only the joining partner (member_two) can mark the welcome envelope as seen';
    END IF;
    IF OLD.member_two_welcome_seen_at IS NOT NULL THEN
      RAISE EXCEPTION 'member_two_welcome_seen_at is already recorded and cannot be overwritten';
    END IF;
    IF NEW.member_two_welcome_seen_at IS NULL THEN
      RAISE EXCEPTION 'member_two_welcome_seen_at cannot be cleared';
    END IF;
  END IF;

  RETURN NEW;
END;
$$;

-- Safe idempotent RPC for member_two to record first-open timestamp once
CREATE OR REPLACE FUNCTION public.mark_welcome_seen(couple_id UUID)
RETURNS TIMESTAMPTZ
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_caller UUID := auth.uid();
  v_couple public.couples%ROWTYPE;
  v_seen_at TIMESTAMPTZ;
BEGIN
  IF v_caller IS NULL THEN
    RAISE EXCEPTION 'Unauthorized';
  END IF;

  SELECT * INTO v_couple
  FROM public.couples c
  WHERE c.id = mark_welcome_seen.couple_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Couple not found';
  END IF;

  IF v_couple.member_two IS DISTINCT FROM v_caller THEN
    RAISE EXCEPTION 'Only member_two can mark the welcome envelope as seen';
  END IF;

  IF v_couple.member_two_welcome_seen_at IS NOT NULL THEN
    RETURN v_couple.member_two_welcome_seen_at;
  END IF;

  v_seen_at := now();
  UPDATE public.couples
  SET member_two_welcome_seen_at = v_seen_at
  WHERE id = v_couple.id;

  RETURN v_seen_at;
END;
$$;

REVOKE ALL ON FUNCTION public.mark_welcome_seen(UUID) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.mark_welcome_seen(UUID) TO authenticated;

-- 2. Rate limiting (10 seconds) on messages and interactions
CREATE OR REPLACE FUNCTION public.enforce_message_rate_limit()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  IF EXISTS (
    SELECT 1
    FROM public.messages m
    WHERE m.couple_id = NEW.couple_id
      AND m.sender_id = NEW.sender_id
      AND m.created_at > now() - interval '10 seconds'
  ) THEN
    RAISE EXCEPTION 'Rate limit: please wait 10 seconds before sending another note'
      USING ERRCODE = 'P0001';
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_messages_rate_limit ON public.messages;
CREATE TRIGGER trg_messages_rate_limit
  BEFORE INSERT ON public.messages
  FOR EACH ROW
  EXECUTE FUNCTION public.enforce_message_rate_limit();

CREATE OR REPLACE FUNCTION public.enforce_interaction_rate_limit()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  IF EXISTS (
    SELECT 1
    FROM public.interactions i
    WHERE i.couple_id = NEW.couple_id
      AND i.sender_id = NEW.sender_id
      AND i.interaction_type = NEW.interaction_type
      AND i.created_at > now() - interval '10 seconds'
  ) THEN
    RAISE EXCEPTION 'Rate limit: please wait 10 seconds before sending the same interaction again'
      USING ERRCODE = 'P0001';
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_interactions_rate_limit ON public.interactions;
CREATE TRIGGER trg_interactions_rate_limit
  BEFORE INSERT ON public.interactions
  FOR EACH ROW
  EXECUTE FUNCTION public.enforce_interaction_rate_limit();

-- 3. Ensure messages & interactions are in supabase_realtime publication
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_publication WHERE pubname = 'supabase_realtime') THEN
    BEGIN
      ALTER PUBLICATION supabase_realtime ADD TABLE public.messages;
    EXCEPTION WHEN duplicate_object THEN NULL;
    END;
    BEGIN
      ALTER PUBLICATION supabase_realtime ADD TABLE public.interactions;
    EXCEPTION WHEN duplicate_object THEN NULL;
    END;
  END IF;
END
$$;
