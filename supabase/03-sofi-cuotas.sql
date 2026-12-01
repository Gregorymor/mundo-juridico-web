BEGIN;
CREATE TABLE IF NOT EXISTS public.sofi_cuotas (
 usuario uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
 dia date NOT NULL,
 consultas integer NOT NULL CHECK (consultas BETWEEN 1 AND 20),
 PRIMARY KEY(usuario,dia)
);
ALTER TABLE public.sofi_cuotas ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.sofi_cuotas FROM PUBLIC, anon, authenticated;
CREATE OR REPLACE FUNCTION public.sofi_reservar_consulta()
RETURNS boolean LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE n integer;
BEGIN
 IF auth.uid() IS NULL OR (auth.jwt()->'app_metadata'->>'app_role') IS DISTINCT FROM 'admin' THEN RETURN false; END IF;
 INSERT INTO public.sofi_cuotas AS q(usuario,dia,consultas)
 VALUES(auth.uid(),(now() AT TIME ZONE 'America/Guayaquil')::date,1)
 ON CONFLICT(usuario,dia) DO UPDATE SET consultas=q.consultas+1 WHERE q.consultas<20
 RETURNING consultas INTO n;
 RETURN n IS NOT NULL;
END;
$$;
REVOKE ALL ON FUNCTION public.sofi_reservar_consulta() FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.sofi_reservar_consulta() TO authenticated;
COMMIT;
