-- Between Us — Day 1: Core Schema (8 tables from docs/CONTRACTS.md)

CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- Shared updated_at trigger function
CREATE OR REPLACE FUNCTION public.set_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$;

-- 1. profiles
CREATE TABLE public.profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  display_name TEXT NOT NULL CHECK (char_length(trim(display_name)) > 0),
  avatar_type TEXT NOT NULL CHECK (avatar_type IN ('boy', 'girl')),
  birth_date DATE NULL,
  hide_activity BOOLEAN NOT NULL DEFAULT false,
  reduce_motion BOOLEAN NOT NULL DEFAULT false,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 2. couples (strictly max 2 members, single active couple per user)
CREATE TABLE public.couples (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  member_one UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  member_two UUID NULL REFERENCES public.profiles(id) ON DELETE SET NULL,
  invite_code TEXT UNIQUE NULL,
  invite_expires_at TIMESTAMPTZ NULL,
  welcome_message TEXT NULL,
  member_two_welcome_seen_at TIMESTAMPTZ NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT couples_distinct_members CHECK (member_two IS NULL OR member_one <> member_two)
);

CREATE UNIQUE INDEX couples_member_one_unique ON public.couples (member_one);
CREATE UNIQUE INDEX couples_member_two_unique ON public.couples (member_two) WHERE member_two IS NOT NULL;

-- Prevent a user from appearing as member_one in one couple and member_two in another
CREATE OR REPLACE FUNCTION public.enforce_single_active_couple()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  IF EXISTS (
    SELECT 1 FROM public.couples c
    WHERE c.id <> NEW.id
      AND (
        c.member_one = NEW.member_one
        OR c.member_two = NEW.member_one
        OR (NEW.member_two IS NOT NULL AND (c.member_one = NEW.member_two OR c.member_two = NEW.member_two))
      )
  ) THEN
    RAISE EXCEPTION 'User can only belong to one active couple';
  END IF;
  RETURN NEW;
END;
$$;

CREATE TRIGGER trg_couples_single_active
  BEFORE INSERT OR UPDATE ON public.couples
  FOR EACH ROW
  EXECUTE FUNCTION public.enforce_single_active_couple();

-- 3. user_statuses (3 independent dimensions)
CREATE TABLE public.user_statuses (
  user_id UUID PRIMARY KEY REFERENCES public.profiles(id) ON DELETE CASCADE,
  couple_id UUID NOT NULL REFERENCES public.couples(id) ON DELETE CASCADE,
  activity_id TEXT NOT NULL DEFAULT 'relaxing'
    CHECK (activity_id IN ('studying', 'at_work', 'working', 'break', 'sleeping', 'relaxing')),
  mood_id TEXT NOT NULL DEFAULT 'normal'
    CHECK (mood_id IN ('normal', 'happy', 'calm', 'sad', 'upset', 'missing_you')),
  availability_id TEXT NOT NULL DEFAULT 'available'
    CHECK (availability_id IN ('available', 'reply_later', 'do_not_disturb')),
  note TEXT NULL,
  activity_expires_at TIMESTAMPTZ NULL,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_user_statuses_couple_id ON public.user_statuses (couple_id);

CREATE TRIGGER trg_user_statuses_updated_at
  BEFORE UPDATE ON public.user_statuses
  FOR EACH ROW
  EXECUTE FUNCTION public.set_updated_at();

-- 4. messages (Little Notes, max 200 chars)
CREATE TABLE public.messages (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  couple_id UUID NOT NULL REFERENCES public.couples(id) ON DELETE CASCADE,
  sender_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  content TEXT NOT NULL CHECK (char_length(trim(content)) > 0 AND char_length(content) <= 200),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_messages_couple_created ON public.messages (couple_id, created_at DESC);

-- 5. interactions (Predefined interactions + full-screen takeovers)
CREATE TABLE public.interactions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  couple_id UUID NOT NULL REFERENCES public.couples(id) ON DELETE CASCADE,
  sender_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  receiver_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  interaction_type TEXT NOT NULL
    CHECK (interaction_type IN ('hug', 'kiss', 'cheer_up', 'im_here', 'thinking_of_you', 'good_night')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  viewed_at TIMESTAMPTZ NULL,
  CONSTRAINT interactions_distinct_users CHECK (sender_id <> receiver_id)
);

CREATE INDEX idx_interactions_couple_created ON public.interactions (couple_id, created_at DESC);

-- 6. sweet_jar_notes (Sweet Jar & Open When notes)
CREATE TABLE public.sweet_jar_notes (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  couple_id UUID NOT NULL REFERENCES public.couples(id) ON DELETE CASCADE,
  author_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  category TEXT NOT NULL DEFAULT 'general'
    CHECK (category IN ('general', 'miss_me', 'sad', 'studying', 'morning')),
  content TEXT NOT NULL CHECK (char_length(trim(content)) > 0),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_sweet_jar_couple_category ON public.sweet_jar_notes (couple_id, category);

CREATE TRIGGER trg_sweet_jar_notes_updated_at
  BEFORE UPDATE ON public.sweet_jar_notes
  FOR EACH ROW
  EXECUTE FUNCTION public.set_updated_at();

-- 7. notification_preferences
CREATE TABLE public.notification_preferences (
  user_id UUID PRIMARY KEY REFERENCES public.profiles(id) ON DELETE CASCADE,
  notes_enabled BOOLEAN NOT NULL DEFAULT true,
  interactions_enabled BOOLEAN NOT NULL DEFAULT true,
  status_notifications_enabled BOOLEAN NOT NULL DEFAULT false,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TRIGGER trg_notification_prefs_updated_at
  BEFORE UPDATE ON public.notification_preferences
  FOR EACH ROW
  EXECUTE FUNCTION public.set_updated_at();

-- 8. device_tokens (FCM/APNs tokens)
CREATE TABLE public.device_tokens (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  platform TEXT NOT NULL CHECK (platform IN ('android', 'ios')),
  token TEXT NOT NULL,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (user_id, platform, token)
);

CREATE TRIGGER trg_device_tokens_updated_at
  BEFORE UPDATE ON public.device_tokens
  FOR EACH ROW
  EXECUTE FUNCTION public.set_updated_at();

-- Enable Supabase Realtime for live couple tables
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_publication WHERE pubname = 'supabase_realtime') THEN
    ALTER PUBLICATION supabase_realtime ADD TABLE
      public.couples,
      public.user_statuses,
      public.messages,
      public.interactions,
      public.sweet_jar_notes;
  END IF;
END
$$;
