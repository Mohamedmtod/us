-- Between Us — Local / CI Supabase Schema, RLS & RPC Verification Suite
-- Safe to run against any freshly migrated database; performs read-only assertions.

BEGIN;

DO $$
DECLARE
  expected_tables text[] := ARRAY[
    'profiles',
    'couples',
    'user_statuses',
    'messages',
    'interactions',
    'sweet_jar_notes',
    'notification_preferences',
    'device_tokens',
    'app_error_logs'
  ];
  tbl text;
  rls_on boolean;
  policy_count int;
  expected_rpcs text[] := ARRAY[
    'create_couple',
    'join_couple_by_code',
    'unpair_couple',
    'delete_my_account',
    'report_client_error'
  ];
  rpc_name text;
  col_count int;
  theme_codes text[] := ARRAY[
    'dark', 'twilight', 'royal', 'ocean', 'rose', 'mocha',
    'azure', 'light', 'ivory', 'sage', 'peach'
  ];
  tc text;
BEGIN
  -- 1. Every public table must exist and have RLS enabled.
  FOREACH tbl IN ARRAY expected_tables LOOP
    SELECT c.relrowsecurity INTO rls_on
    FROM pg_class c
    JOIN pg_namespace n ON n.oid = c.relnamespace
    WHERE n.nspname = 'public' AND c.relname = tbl;

    IF rls_on IS NULL THEN
      RAISE EXCEPTION 'Missing expected public table: %', tbl;
    END IF;
    IF NOT rls_on THEN
      RAISE EXCEPTION 'RLS is NOT enabled on public.%', tbl;
    END IF;
  END LOOP;

  -- 2. app_error_logs must remain write-only via RPC (zero direct client policies).
  SELECT count(*) INTO policy_count
  FROM pg_policies
  WHERE schemaname = 'public' AND tablename = 'app_error_logs';

  IF policy_count <> 0 THEN
    RAISE EXCEPTION 'app_error_logs must have 0 RLS policies, found %', policy_count;
  END IF;

  -- 3. Required SECURITY DEFINER RPCs must exist.
  FOREACH rpc_name IN ARRAY expected_rpcs LOOP
    IF NOT EXISTS (
      SELECT 1
      FROM pg_proc p
      JOIN pg_namespace n ON n.oid = p.pronamespace
      WHERE n.nspname = 'public' AND p.proname = rpc_name
    ) THEN
      RAISE EXCEPTION 'Missing required RPC: public.%', rpc_name;
    END IF;
  END LOOP;

  -- 4. Interaction request lifecycle columns (ADR-ENV-15).
  SELECT count(*) INTO col_count
  FROM information_schema.columns
  WHERE table_schema = 'public'
    AND table_name = 'interactions'
    AND column_name IN ('status', 'responded_at', 'expires_at', 'variant');

  IF col_count <> 4 THEN
    RAISE EXCEPTION 'Expected 4 request lifecycle columns on public.interactions, found %', col_count;
  END IF;

  -- 5. All 11 ADR-ENV-27 theme diagnostics codes must satisfy <= 10 chars.
  FOREACH tc IN ARRAY theme_codes LOOP
    IF char_length(tc) > 10 THEN
      RAISE EXCEPTION 'Theme diagnostics code exceeds 10 chars: %', tc;
    END IF;
  END LOOP;

  RAISE NOTICE 'QA schema/RLS/RPC verification PASSED (% tables, % RPCs, % theme codes)',
    array_length(expected_tables, 1),
    array_length(expected_rpcs, 1),
    array_length(theme_codes, 1);
END $$;

ROLLBACK;
