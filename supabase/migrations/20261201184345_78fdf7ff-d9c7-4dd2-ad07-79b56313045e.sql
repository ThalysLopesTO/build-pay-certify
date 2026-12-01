CREATE TABLE public.change_history (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid,
  table_name text NOT NULL,
  record_id uuid,
  changed_by uuid,
  old_values jsonb,
  new_values jsonb,
  created_at timestamptz NOT NULL DEFAULT now()
);
GRANT SELECT ON public.change_history TO authenticated;
GRANT ALL ON public.change_history TO service_role;
ALTER TABLE public.change_history ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Admins read company change history" ON public.change_history FOR SELECT TO authenticated
USING (public.is_super_admin() OR (public.is_company_admin() AND company_id = public.get_user_company_id()));
CREATE INDEX change_history_company_idx ON public.change_history(company_id, created_at DESC);

CREATE OR REPLACE FUNCTION public.log_jobsite_status_change() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  IF NEW.status IS DISTINCT FROM OLD.status THEN
    INSERT INTO public.change_history(company_id, table_name, record_id, changed_by, old_values, new_values)
    VALUES (NEW.company_id, 'jobsites', NEW.id, auth.uid(),
      jsonb_build_object('status', OLD.status, 'name', OLD.name),
      jsonb_build_object('status', NEW.status, 'name', NEW.name));
  END IF;
  RETURN NEW;
END $$;
CREATE TRIGGER jobsites_status_history AFTER UPDATE ON public.jobsites
FOR EACH ROW EXECUTE FUNCTION public.log_jobsite_status_change();

CREATE OR REPLACE FUNCTION public.log_company_settings_change() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  IF to_jsonb(NEW) - 'updated_at' IS DISTINCT FROM to_jsonb(OLD) - 'updated_at' THEN
    INSERT INTO public.change_history(company_id, table_name, record_id, changed_by, old_values, new_values)
    VALUES (NEW.company_id, 'company_settings', NEW.id, auth.uid(), to_jsonb(OLD), to_jsonb(NEW));
  END IF;
  RETURN NEW;
END $$;
CREATE TRIGGER company_settings_history AFTER UPDATE ON public.company_settings
FOR EACH ROW EXECUTE FUNCTION public.log_company_settings_change();