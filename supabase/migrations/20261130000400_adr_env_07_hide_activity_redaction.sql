-- Between Us — Day 2: ADR-ENV-07 Real Database-Level hide_activity Redaction
-- + Atomic 3D partial-update RPC for user_statuses.

-- 1. Tighten user_statuses SELECT RLS so partner CANNOT read raw activity_id
--    or activity_expires_at directly when user has hide_activity = true.
DROP POLICY IF EXISTS "user_statuses_select_couple" ON public.user_statuses;

CREATE POLICY "user_statuses_select_self_or_visible_partner"
  ON public.user_statuses FOR SELECT
  TO authenticated
  USING (
    user_id = auth.uid()
    OR (
      public.is_couple_member(couple_id)
      AND NOT EXISTS (
        SELECT 1
        FROM public.profiles p
        WHERE p.id = user_statuses.user_id
          AND p.hide_activity = true
      )
    )
  );

-- 2. Database-level redacted partner status query (ADR-ENV-07).
--    When partner has hide_activity = true, returns activity_id = 'relaxing',
--    activity_expires_at = NULL, and note = NULL while preserving mood & availability.
CREATE OR REPLACE FUNCTION public.get_partner_status()
RETURNS TABLE (
  user_id UUID,
  couple_id UUID,
  activity_id TEXT,
  mood_id TEXT,
  availability_id TEXT,
  note TEXT,
  activity_expires_at TIMESTAMPTZ,
  updated_at TIMESTAMPTZ
)
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_caller UUID := auth.uid();
  v_couple public.couples%ROWTYPE;
  v_partner_id UUID;
BEGIN
  IF v_caller IS NULL THEN
    RAISE EXCEPTION 'Unauthorized';
  END IF;

  SELECT * INTO v_couple
  FROM public.couples c
  WHERE c.member_one = v_caller OR c.member_two = v_caller
  LIMIT 1;

  IF NOT FOUND THEN
    RETURN;
  END IF;

  v_partner_id := CASE
    WHEN v_couple.member_one = v_caller THEN v_couple.member_two
    ELSE v_couple.member_one
  END;

  IF v_partner_id IS NULL THEN
    RETURN;
  END IF;

  RETURN QUERY
  SELECT
    s.user_id,
    s.couple_id,
    CASE WHEN p.hide_activity THEN 'relaxing'::TEXT ELSE s.activity_id END AS activity_id,
    s.mood_id,
    s.availability_id,
    CASE WHEN p.hide_activity THEN NULL::TEXT ELSE s.note END AS note,
    CASE WHEN p.hide_activity THEN NULL::TIMESTAMPTZ ELSE s.activity_expires_at END AS activity_expires_at,
    s.updated_at
  FROM public.user_statuses s
  JOIN public.profiles p ON p.id = s.user_id
  WHERE s.user_id = v_partner_id
    AND s.couple_id = v_couple.id;
END;
$$;

REVOKE ALL ON FUNCTION public.get_partner_status() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_partner_status() TO authenticated;

-- 3. Atomic 3-dimension partial status update (never overwrites omitted dimensions).
CREATE OR REPLACE FUNCTION public.upsert_my_status(
  p_activity_id TEXT DEFAULT NULL,
  p_mood_id TEXT DEFAULT NULL,
  p_availability_id TEXT DEFAULT NULL,
  p_note TEXT DEFAULT NULL,
  p_clear_note BOOLEAN DEFAULT false,
  p_activity_expires_at TIMESTAMPTZ DEFAULT NULL,
  p_clear_expiry BOOLEAN DEFAULT false
)
RETURNS public.user_statuses
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_caller UUID := auth.uid();
  v_couple_id UUID;
  v_result public.user_statuses%ROWTYPE;
BEGIN
  IF v_caller IS NULL THEN
    RAISE EXCEPTION 'Unauthorized';
  END IF;

  SELECT c.id INTO v_couple_id
  FROM public.couples c
  WHERE c.member_one = v_caller OR c.member_two = v_caller
  LIMIT 1;

  IF v_couple_id IS NULL THEN
    RAISE EXCEPTION 'User must belong to a couple before updating status';
  END IF;

  INSERT INTO public.user_statuses (
    user_id,
    couple_id,
    activity_id,
    mood_id,
    availability_id,
    note,
    activity_expires_at
  )
  VALUES (
    v_caller,
    v_couple_id,
    COALESCE(p_activity_id, 'relaxing'),
    COALESCE(p_mood_id, 'normal'),
    COALESCE(p_availability_id, 'available'),
    CASE WHEN p_clear_note THEN NULL ELSE p_note END,
    CASE WHEN p_clear_expiry THEN NULL ELSE p_activity_expires_at END
  )
  ON CONFLICT (user_id) DO UPDATE
  SET
    couple_id = v_couple_id,
    activity_id = COALESCE(p_activity_id, public.user_statuses.activity_id),
    mood_id = COALESCE(p_mood_id, public.user_statuses.mood_id),
    availability_id = COALESCE(p_availability_id, public.user_statuses.availability_id),
    note = CASE
      WHEN p_clear_note THEN NULL
      WHEN p_note IS NOT NULL THEN p_note
      ELSE public.user_statuses.note
    END,
    activity_expires_at = CASE
      WHEN p_clear_expiry THEN NULL
      WHEN p_activity_expires_at IS NOT NULL THEN p_activity_expires_at
      ELSE public.user_statuses.activity_expires_at
    END,
    updated_at = now()
  RETURNING * INTO v_result;

  RETURN v_result;
END;
$$;

REVOKE ALL ON FUNCTION public.upsert_my_status(TEXT, TEXT, TEXT, TEXT, BOOLEAN, TIMESTAMPTZ, BOOLEAN) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.upsert_my_status(TEXT, TEXT, TEXT, TEXT, BOOLEAN, TIMESTAMPTZ, BOOLEAN) TO authenticated;

-- Ensure profiles is also in Realtime publication so hide_activity toggles notify partner
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_publication WHERE pubname = 'supabase_realtime') THEN
    BEGIN
      ALTER PUBLICATION supabase_realtime ADD TABLE public.profiles;
    EXCEPTION WHEN duplicate_object THEN
      NULL;
    END;
  END IF;
END
$$;
