-- Between Us — Day 1: SECURITY DEFINER RPCs (Exact signatures per docs/CONTRACTS.md)

-- Internal helper to generate a clean 8-char invite code (excludes ambiguous 0/O/1/I)
CREATE OR REPLACE FUNCTION public._random_invite_code()
RETURNS TEXT
LANGUAGE plpgsql
AS $$
DECLARE
  chars CONSTANT TEXT := 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  result TEXT := '';
  i INT;
BEGIN
  FOR i IN 1..8 LOOP
    result := result || substr(chars, 1 + floor(random() * length(chars))::INT, 1);
  END LOOP;
  RETURN result;
END;
$$;

-- 1. create_couple(member_one_id UUID, welcome_message TEXT) -> couples.id
CREATE OR REPLACE FUNCTION public.create_couple(
  member_one_id UUID,
  welcome_message TEXT DEFAULT NULL
)
RETURNS UUID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_caller UUID := auth.uid();
  v_couple_id UUID;
  v_code TEXT;
  v_attempts INT := 0;
BEGIN
  IF v_caller IS NULL OR v_caller <> member_one_id THEN
    RAISE EXCEPTION 'Unauthorized: caller must match member_one_id';
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.profiles p WHERE p.id = v_caller) THEN
    RAISE EXCEPTION 'Profile must be created before creating a couple';
  END IF;

  IF EXISTS (
    SELECT 1 FROM public.couples c
    WHERE c.member_one = v_caller OR c.member_two = v_caller
  ) THEN
    RAISE EXCEPTION 'User is already part of an active couple';
  END IF;

  LOOP
    v_attempts := v_attempts + 1;
    v_code := public._random_invite_code();
    EXIT WHEN NOT EXISTS (SELECT 1 FROM public.couples c WHERE c.invite_code = v_code);
    IF v_attempts >= 10 THEN
      RAISE EXCEPTION 'Failed to generate unique invite code';
    END IF;
  END LOOP;

  INSERT INTO public.couples (
    member_one,
    invite_code,
    invite_expires_at,
    welcome_message
  )
  VALUES (
    v_caller,
    v_code,
    now() + interval '24 hours',
    NULLIF(trim(COALESCE(welcome_message, '')), '')
  )
  RETURNING id INTO v_couple_id;

  RETURN v_couple_id;
END;
$$;

-- 2. generate_invite_code(couple_id UUID) -> invite_code TEXT
CREATE OR REPLACE FUNCTION public.generate_invite_code(couple_id UUID)
RETURNS TEXT
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_caller UUID := auth.uid();
  v_couple public.couples%ROWTYPE;
  v_code TEXT;
  v_attempts INT := 0;
BEGIN
  IF v_caller IS NULL THEN
    RAISE EXCEPTION 'Unauthorized';
  END IF;

  SELECT * INTO v_couple
  FROM public.couples c
  WHERE c.id = generate_invite_code.couple_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Couple not found';
  END IF;

  IF v_couple.member_one <> v_caller THEN
    RAISE EXCEPTION 'Only the couple creator can generate an invite code';
  END IF;

  IF v_couple.member_two IS NOT NULL THEN
    RAISE EXCEPTION 'Couple already has two members';
  END IF;

  LOOP
    v_attempts := v_attempts + 1;
    v_code := public._random_invite_code();
    EXIT WHEN NOT EXISTS (SELECT 1 FROM public.couples c WHERE c.invite_code = v_code);
    IF v_attempts >= 10 THEN
      RAISE EXCEPTION 'Failed to generate unique invite code';
    END IF;
  END LOOP;

  UPDATE public.couples
  SET invite_code = v_code,
      invite_expires_at = now() + interval '24 hours'
  WHERE id = v_couple.id;

  RETURN v_code;
END;
$$;

-- 3. redeem_invite_code(invite_code TEXT, member_two_id UUID) -> couples.id
CREATE OR REPLACE FUNCTION public.redeem_invite_code(
  invite_code TEXT,
  member_two_id UUID
)
RETURNS UUID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_caller UUID := auth.uid();
  v_normalized_code TEXT := upper(trim(COALESCE(invite_code, '')));
  v_couple public.couples%ROWTYPE;
BEGIN
  IF v_caller IS NULL OR v_caller <> member_two_id THEN
    RAISE EXCEPTION 'Unauthorized: caller must match member_two_id';
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.profiles p WHERE p.id = v_caller) THEN
    RAISE EXCEPTION 'Profile must be created before joining a couple';
  END IF;

  IF EXISTS (
    SELECT 1 FROM public.couples c
    WHERE c.member_one = v_caller OR c.member_two = v_caller
  ) THEN
    RAISE EXCEPTION 'User is already part of an active couple';
  END IF;

  IF v_normalized_code = '' THEN
    RAISE EXCEPTION 'Invite code is required';
  END IF;

  SELECT * INTO v_couple
  FROM public.couples c
  WHERE c.invite_code = v_normalized_code
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Invalid or already used invite code';
  END IF;

  IF v_couple.member_two IS NOT NULL THEN
    RAISE EXCEPTION 'Couple already has two members';
  END IF;

  IF v_couple.member_one = v_caller THEN
    RAISE EXCEPTION 'You cannot redeem your own invite code';
  END IF;

  IF v_couple.invite_expires_at IS NULL OR v_couple.invite_expires_at < now() THEN
    RAISE EXCEPTION 'Invite code has expired';
  END IF;

  UPDATE public.couples
  SET member_two = v_caller,
      invite_code = NULL,
      invite_expires_at = NULL
  WHERE id = v_couple.id;

  RETURN v_couple.id;
END;
$$;

-- 4. unpair_couple(couple_id UUID) -> void
CREATE OR REPLACE FUNCTION public.unpair_couple(couple_id UUID)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_caller UUID := auth.uid();
  v_deleted_id UUID;
BEGIN
  IF v_caller IS NULL THEN
    RAISE EXCEPTION 'Unauthorized';
  END IF;

  DELETE FROM public.couples c
  WHERE c.id = unpair_couple.couple_id
    AND (c.member_one = v_caller OR c.member_two = v_caller)
  RETURNING c.id INTO v_deleted_id;

  IF v_deleted_id IS NULL THEN
    RAISE EXCEPTION 'Couple not found or caller is not a member';
  END IF;
END;
$$;

-- 5. delete_user_account(user_id UUID) -> void
CREATE OR REPLACE FUNCTION public.delete_user_account(user_id UUID)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, auth
AS $$
DECLARE
  v_caller UUID := auth.uid();
BEGIN
  IF v_caller IS NULL OR v_caller <> delete_user_account.user_id THEN
    RAISE EXCEPTION 'Unauthorized: caller can only delete their own account';
  END IF;

  -- Unpair / remove couple first so partner is cleanly freed
  DELETE FROM public.couples
  WHERE member_one = v_caller OR member_two = v_caller;

  -- Remove auth user (cascades profiles & user-owned tables)
  DELETE FROM auth.users
  WHERE id = v_caller;
END;
$$;

-- Function privilege locks
REVOKE ALL ON FUNCTION public._random_invite_code() FROM PUBLIC, anon, authenticated;

REVOKE ALL ON FUNCTION public.create_couple(UUID, TEXT) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.create_couple(UUID, TEXT) TO authenticated;

REVOKE ALL ON FUNCTION public.generate_invite_code(UUID) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.generate_invite_code(UUID) TO authenticated;

REVOKE ALL ON FUNCTION public.redeem_invite_code(TEXT, UUID) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.redeem_invite_code(TEXT, UUID) TO authenticated;

REVOKE ALL ON FUNCTION public.unpair_couple(UUID) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.unpair_couple(UUID) TO authenticated;

REVOKE ALL ON FUNCTION public.delete_user_account(UUID) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.delete_user_account(UUID) TO authenticated;
