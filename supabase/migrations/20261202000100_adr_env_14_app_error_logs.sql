-- Between Us — Day 10: ADR-ENV-14 central client diagnostics.
-- Adds public.app_error_logs (write-only through report_client_error) and a
-- 30-day retention job. No existing table, enum or RPC signature changes.

CREATE TABLE IF NOT EXISTS public.app_error_logs (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
  -- Derived from auth.uid() inside the RPC (never client-supplied). Kept
  -- nullable so deleting an account preserves the diagnostic row anonymously.
  user_id     UUID NULL REFERENCES auth.users (id) ON DELETE SET NULL,
  severity    TEXT NOT NULL,
  source      TEXT NOT NULL,
  operation   TEXT NOT NULL,
  route       TEXT NULL,
  error_type  TEXT NOT NULL,
  error_code  TEXT NULL,
  message     TEXT NOT NULL,
  stack_trace TEXT NULL,
  platform    TEXT NULL,
  app_version TEXT NULL,
  locale      TEXT NULL,
  theme       TEXT NULL,
  context     JSONB NOT NULL DEFAULT '{}'::jsonb,
  CONSTRAINT app_error_logs_severity_chk
    CHECK (severity IN ('info', 'warning', 'error', 'fatal')),
  CONSTRAINT app_error_logs_source_chk
    CHECK (source IN ('flutter', 'platform', 'repository', 'ui', 'bootstrap',
                      'auth', 'routing', 'push', 'widget_sync', 'lifecycle')),
  CONSTRAINT app_error_logs_sizes_chk CHECK (
    char_length(operation) <= 80
    AND (route IS NULL OR char_length(route) <= 120)
    AND char_length(error_type) <= 120
    AND (error_code IS NULL OR char_length(error_code) <= 60)
    AND char_length(message) <= 500
    AND (stack_trace IS NULL OR char_length(stack_trace) <= 4000)
    AND (platform IS NULL OR char_length(platform) <= 20)
    AND (app_version IS NULL OR char_length(app_version) <= 40)
    AND (locale IS NULL OR char_length(locale) <= 10)
    AND (theme IS NULL OR char_length(theme) <= 10)
    AND octet_length(context::text) <= 2000
  )
);

-- Newest-first diagnosis and per-user rate limiting / lookups.
CREATE INDEX IF NOT EXISTS app_error_logs_created_at_idx
  ON public.app_error_logs (created_at DESC);
CREATE INDEX IF NOT EXISTS app_error_logs_user_created_idx
  ON public.app_error_logs (user_id, created_at DESC);

-- RLS on, and deliberately NO policies: no client can SELECT/UPDATE/DELETE.
-- Only the project owner (dashboard / service role) can read the table.
ALTER TABLE public.app_error_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.app_error_logs FORCE ROW LEVEL SECURITY;
REVOKE ALL ON public.app_error_logs FROM PUBLIC, anon, authenticated;

-- Sole client write path.
CREATE OR REPLACE FUNCTION public.report_client_error(
  p_severity    TEXT,
  p_source      TEXT,
  p_operation   TEXT,
  p_route       TEXT,
  p_error_type  TEXT,
  p_error_code  TEXT,
  p_message     TEXT,
  p_stack_trace TEXT,
  p_platform    TEXT,
  p_app_version TEXT,
  p_locale      TEXT,
  p_theme       TEXT,
  p_context     JSONB
)
RETURNS UUID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_caller  UUID := auth.uid();
  v_ctx     JSONB := COALESCE(p_context, '{}'::jsonb);
  v_clean   JSONB := '{}'::jsonb;
  v_key     TEXT;
  v_val     JSONB;
  v_id      UUID;
  -- Only these scalar keys may carry diagnostic context. Anything else
  -- (potentially user-entered text) is silently dropped.
  v_allowed CONSTANT TEXT[] := ARRAY[
    'attempt', 'http_status', 'queue_size', 'connectivity', 'retry',
    'feature', 'event_type', 'duration_ms', 'status', 'phase', 'count'
  ];
  v_max_per_hour CONSTANT INT := 60;
BEGIN
  IF v_caller IS NULL THEN
    RAISE EXCEPTION 'Unauthorized';
  END IF;

  IF p_severity IS NULL OR p_severity NOT IN ('info', 'warning', 'error', 'fatal') THEN
    RAISE EXCEPTION 'Invalid severity' USING ERRCODE = 'check_violation';
  END IF;
  IF p_source IS NULL OR p_source NOT IN (
    'flutter', 'platform', 'repository', 'ui', 'bootstrap',
    'auth', 'routing', 'push', 'widget_sync', 'lifecycle'
  ) THEN
    RAISE EXCEPTION 'Invalid source' USING ERRCODE = 'check_violation';
  END IF;

  IF p_operation IS NULL OR p_error_type IS NULL OR p_message IS NULL
     OR char_length(p_operation) > 80
     OR char_length(p_error_type) > 120
     OR char_length(p_message) > 500
     OR (p_route IS NOT NULL AND char_length(p_route) > 120)
     OR (p_error_code IS NOT NULL AND char_length(p_error_code) > 60)
     OR (p_stack_trace IS NOT NULL AND char_length(p_stack_trace) > 4000)
     OR (p_platform IS NOT NULL AND char_length(p_platform) > 20)
     OR (p_app_version IS NOT NULL AND char_length(p_app_version) > 40)
     OR (p_locale IS NOT NULL AND char_length(p_locale) > 10)
     OR (p_theme IS NOT NULL AND char_length(p_theme) > 10)
  THEN
    RAISE EXCEPTION 'Field missing or too large' USING ERRCODE = 'check_violation';
  END IF;

  -- Allowlisted, scalar, short context values only.
  IF jsonb_typeof(v_ctx) = 'object' THEN
    FOR v_key, v_val IN SELECT key, value FROM jsonb_each(v_ctx) LOOP
      IF v_key = ANY (v_allowed)
         AND jsonb_typeof(v_val) IN ('string', 'number', 'boolean')
         AND char_length(v_val::text) <= 100 THEN
        v_clean := v_clean || jsonb_build_object(v_key, v_val);
      END IF;
    END LOOP;
  END IF;

  -- Rate limit: silently ignore beyond N rows per user per hour so a client
  -- stuck in an error loop can never flood the table or loop on the error.
  IF (
    SELECT count(*) FROM public.app_error_logs l
    WHERE l.user_id = v_caller AND l.created_at > now() - interval '1 hour'
  ) >= v_max_per_hour THEN
    RETURN NULL;
  END IF;

  INSERT INTO public.app_error_logs (
    user_id, severity, source, operation, route, error_type, error_code,
    message, stack_trace, platform, app_version, locale, theme, context
  ) VALUES (
    v_caller, p_severity, p_source, p_operation, p_route, p_error_type,
    p_error_code, p_message, p_stack_trace, p_platform, p_app_version,
    p_locale, p_theme, v_clean
  )
  RETURNING id INTO v_id;

  -- Opportunistic retention (independent of pg_cron availability).
  IF random() < 0.02 THEN
    DELETE FROM public.app_error_logs
    WHERE id IN (
      SELECT id FROM public.app_error_logs
      WHERE created_at < now() - interval '30 days'
      LIMIT 500
    );
  END IF;

  RETURN v_id;
END;
$$;

REVOKE ALL ON FUNCTION public.report_client_error(
  TEXT, TEXT, TEXT, TEXT, TEXT, TEXT, TEXT, TEXT, TEXT, TEXT, TEXT, TEXT, JSONB
) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.report_client_error(
  TEXT, TEXT, TEXT, TEXT, TEXT, TEXT, TEXT, TEXT, TEXT, TEXT, TEXT, TEXT, JSONB
) TO authenticated;

-- 30-day retention. Scheduled with pg_cron when the extension can be enabled
-- (Supabase free tier supports it); otherwise the opportunistic purge inside
-- report_client_error() still enforces retention.
CREATE OR REPLACE FUNCTION public.purge_app_error_logs()
RETURNS BIGINT
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_deleted BIGINT;
BEGIN
  DELETE FROM public.app_error_logs WHERE created_at < now() - interval '30 days';
  GET DIAGNOSTICS v_deleted = ROW_COUNT;
  RETURN v_deleted;
END;
$$;
REVOKE ALL ON FUNCTION public.purge_app_error_logs() FROM PUBLIC, anon, authenticated;

DO $$
BEGIN
  BEGIN
    CREATE EXTENSION IF NOT EXISTS pg_cron;
  EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'pg_cron unavailable (%); relying on opportunistic purge', SQLERRM;
    RETURN;
  END;

  BEGIN
    PERFORM cron.unschedule('app_error_logs_retention');
  EXCEPTION WHEN OTHERS THEN
    NULL; -- job did not exist yet
  END;

  PERFORM cron.schedule(
    'app_error_logs_retention',
    '17 3 * * *',
    'SELECT public.purge_app_error_logs()'
  );
EXCEPTION WHEN OTHERS THEN
  RAISE NOTICE 'Could not schedule retention job (%); relying on opportunistic purge', SQLERRM;
END;
$$;
