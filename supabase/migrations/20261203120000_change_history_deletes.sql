-- Keep a full copy of important rows when they are deleted, and of every
-- jobsite edit, in public.change_history (who, when, before, after).
--
-- Why: in Nov 2026 jobsites and their punches were deleted and a company's
-- details overwritten, and the only way back was a Supabase backup. With
-- this, a deleted row can be put back straight from change_history.
--
-- Builds on 20261201184345 (change_history table + jobsite status /
-- company_settings triggers). Safe to run more than once.
--
-- Restore one deleted row (example):
--   INSERT INTO public.jobsites
--   SELECT * FROM json_populate_record(NULL::public.jobsites,
--     (SELECT old_values::json FROM public.change_history WHERE id = '<history id>'));

ALTER TABLE public.change_history
  ADD COLUMN IF NOT EXISTS action TEXT;

CREATE INDEX IF NOT EXISTS change_history_record_idx
  ON public.change_history (table_name, record_id);

CREATE OR REPLACE FUNCTION public.log_row_history()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_old jsonb := to_jsonb(OLD);
  v_new jsonb;
  v_row jsonb;
BEGIN
  IF TG_OP = 'DELETE' THEN
    v_row := v_old;
  ELSE
    v_new := to_jsonb(NEW);
    -- Ignore saves that change nothing but the timestamp
    IF (v_old - 'updated_at') IS NOT DISTINCT FROM (v_new - 'updated_at') THEN
      RETURN NEW;
    END IF;
    v_row := v_new;
  END IF;

  INSERT INTO public.change_history (company_id, table_name, record_id, changed_by, action, old_values, new_values)
  VALUES (
    NULLIF(v_row->>'company_id', '')::uuid,
    TG_TABLE_NAME,
    NULLIF(v_row->>'id', '')::uuid,
    auth.uid(),
    lower(TG_OP),
    v_old,
    v_new
  );

  RETURN COALESCE(NEW, OLD);
END;
$$;

-- Deletions of the data clients care about most
DO $$
DECLARE
  t text;
BEGIN
  FOREACH t IN ARRAY ARRAY[
    'jobsites', 'timesheets', 'weekly_timesheets', 'manual_timesheets',
    'invoices', 'quotes', 'clients', 'material_requests',
    'daily_reports', 'attention_reports'
  ] LOOP
    IF to_regclass('public.' || t) IS NOT NULL THEN
      EXECUTE format('DROP TRIGGER IF EXISTS %I ON public.%I', t || '_delete_history', t);
      EXECUTE format(
        'CREATE TRIGGER %I AFTER DELETE ON public.%I FOR EACH ROW EXECUTE FUNCTION public.log_row_history()',
        t || '_delete_history', t);
    END IF;
  END LOOP;
END $$;

-- Every jobsite edit (name, address, dates, status...). Replaces the
-- status-only trigger so a status change is not logged twice.
DROP TRIGGER IF EXISTS jobsites_status_history ON public.jobsites;
DROP TRIGGER IF EXISTS jobsites_edit_history ON public.jobsites;
CREATE TRIGGER jobsites_edit_history
AFTER UPDATE ON public.jobsites
FOR EACH ROW EXECUTE FUNCTION public.log_row_history();
