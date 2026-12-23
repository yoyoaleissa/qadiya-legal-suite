-- Firm membership is managed by create_firm_for_current_user() and accept_firm_invitation().
-- Both are SECURITY DEFINER, so current_user is their owner and the check below does not
-- apply to them. Keep this function SECURITY INVOKER (the default).
CREATE OR REPLACE FUNCTION public.protect_profile_firm()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = public
AS $$
BEGIN
  IF current_user IN ('authenticated', 'anon') THEN
    IF TG_OP = 'INSERT' AND NEW.firm_id IS NOT NULL THEN
      RAISE EXCEPTION 'Firm membership can only be set by creating a firm or accepting an invitation'
        USING ERRCODE = '42501';
    END IF;
    IF TG_OP = 'UPDATE' AND NEW.firm_id IS DISTINCT FROM OLD.firm_id THEN
      RAISE EXCEPTION 'Firm membership can only be changed by creating a firm or accepting an invitation'
        USING ERRCODE = '42501';
    END IF;
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_protect_profile_firm ON public.profiles;
CREATE TRIGGER trg_protect_profile_firm
  BEFORE INSERT OR UPDATE ON public.profiles
  FOR EACH ROW EXECUTE FUNCTION public.protect_profile_firm();
