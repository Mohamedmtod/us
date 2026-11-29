-- Between Us — Day 1: Strict Couple-Level RLS Policies

-- Helper functions (SECURITY DEFINER to avoid recursive RLS lookups)
CREATE OR REPLACE FUNCTION public.is_couple_member(target_couple_id UUID)
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.couples c
    WHERE c.id = target_couple_id
      AND (c.member_one = auth.uid() OR c.member_two = auth.uid())
  );
$$;

CREATE OR REPLACE FUNCTION public.shares_couple_with(other_user_id UUID)
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.couples c
    WHERE (c.member_one = auth.uid() AND c.member_two = other_user_id)
       OR (c.member_two = auth.uid() AND c.member_one = other_user_id)
  );
$$;

REVOKE ALL ON FUNCTION public.is_couple_member(UUID) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.is_couple_member(UUID) TO authenticated;

REVOKE ALL ON FUNCTION public.shares_couple_with(UUID) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.shares_couple_with(UUID) TO authenticated;

-- Enable RLS on all 8 tables
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.couples ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_statuses ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.interactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.sweet_jar_notes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notification_preferences ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.device_tokens ENABLE ROW LEVEL SECURITY;

-- 1. profiles
CREATE POLICY "profiles_select_self_or_partner"
  ON public.profiles FOR SELECT
  TO authenticated
  USING (id = auth.uid() OR public.shares_couple_with(id));

CREATE POLICY "profiles_insert_own"
  ON public.profiles FOR INSERT
  TO authenticated
  WITH CHECK (id = auth.uid());

CREATE POLICY "profiles_update_own"
  ON public.profiles FOR UPDATE
  TO authenticated
  USING (id = auth.uid())
  WITH CHECK (id = auth.uid());

CREATE POLICY "profiles_delete_own"
  ON public.profiles FOR DELETE
  TO authenticated
  USING (id = auth.uid());

-- 2. couples
-- Direct reads allowed only to members; invite redemption & creation go through SECURITY DEFINER RPCs.
CREATE POLICY "couples_select_members"
  ON public.couples FOR SELECT
  TO authenticated
  USING (member_one = auth.uid() OR member_two = auth.uid());

-- Allow member_two to mark welcome envelope as seen while protecting immutable fields via trigger
CREATE POLICY "couples_update_member_two_welcome_seen"
  ON public.couples FOR UPDATE
  TO authenticated
  USING (member_two = auth.uid())
  WITH CHECK (member_two = auth.uid());

CREATE OR REPLACE FUNCTION public.protect_couples_immutable_columns()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  -- Allow privileged RPC / postgres roles (when called by SECURITY DEFINER owner)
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

  RETURN NEW;
END;
$$;

CREATE TRIGGER trg_protect_couples_columns
  BEFORE UPDATE ON public.couples
  FOR EACH ROW
  EXECUTE FUNCTION public.protect_couples_immutable_columns();

-- 3. user_statuses
CREATE POLICY "user_statuses_select_couple"
  ON public.user_statuses FOR SELECT
  TO authenticated
  USING (user_id = auth.uid() OR public.is_couple_member(couple_id));

CREATE POLICY "user_statuses_insert_own"
  ON public.user_statuses FOR INSERT
  TO authenticated
  WITH CHECK (user_id = auth.uid() AND public.is_couple_member(couple_id));

CREATE POLICY "user_statuses_update_own"
  ON public.user_statuses FOR UPDATE
  TO authenticated
  USING (user_id = auth.uid() AND public.is_couple_member(couple_id))
  WITH CHECK (user_id = auth.uid() AND public.is_couple_member(couple_id));

CREATE POLICY "user_statuses_delete_own"
  ON public.user_statuses FOR DELETE
  TO authenticated
  USING (user_id = auth.uid());

-- 4. messages
CREATE POLICY "messages_select_couple"
  ON public.messages FOR SELECT
  TO authenticated
  USING (public.is_couple_member(couple_id));

CREATE POLICY "messages_insert_sender_member"
  ON public.messages FOR INSERT
  TO authenticated
  WITH CHECK (sender_id = auth.uid() AND public.is_couple_member(couple_id));

-- 5. interactions
CREATE POLICY "interactions_select_couple"
  ON public.interactions FOR SELECT
  TO authenticated
  USING (public.is_couple_member(couple_id));

CREATE POLICY "interactions_insert_sender_member"
  ON public.interactions FOR INSERT
  TO authenticated
  WITH CHECK (
    sender_id = auth.uid()
    AND receiver_id <> auth.uid()
    AND public.is_couple_member(couple_id)
    AND public.shares_couple_with(receiver_id)
  );

CREATE POLICY "interactions_update_receiver_viewed"
  ON public.interactions FOR UPDATE
  TO authenticated
  USING (receiver_id = auth.uid() AND public.is_couple_member(couple_id))
  WITH CHECK (receiver_id = auth.uid() AND public.is_couple_member(couple_id));

-- 6. sweet_jar_notes
CREATE POLICY "sweet_jar_select_couple"
  ON public.sweet_jar_notes FOR SELECT
  TO authenticated
  USING (public.is_couple_member(couple_id));

CREATE POLICY "sweet_jar_insert_author_member"
  ON public.sweet_jar_notes FOR INSERT
  TO authenticated
  WITH CHECK (author_id = auth.uid() AND public.is_couple_member(couple_id));

CREATE POLICY "sweet_jar_update_author"
  ON public.sweet_jar_notes FOR UPDATE
  TO authenticated
  USING (author_id = auth.uid() AND public.is_couple_member(couple_id))
  WITH CHECK (author_id = auth.uid() AND public.is_couple_member(couple_id));

CREATE POLICY "sweet_jar_delete_author"
  ON public.sweet_jar_notes FOR DELETE
  TO authenticated
  USING (author_id = auth.uid() AND public.is_couple_member(couple_id));

-- 7. notification_preferences
CREATE POLICY "notification_prefs_all_own"
  ON public.notification_preferences FOR ALL
  TO authenticated
  USING (user_id = auth.uid())
  WITH CHECK (user_id = auth.uid());

-- 8. device_tokens
CREATE POLICY "device_tokens_all_own"
  ON public.device_tokens FOR ALL
  TO authenticated
  USING (user_id = auth.uid())
  WITH CHECK (user_id = auth.uid());
