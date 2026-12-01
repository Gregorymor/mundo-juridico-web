-- Ejecutar en SQL Editor tras revisar el alcance. No elimina archivos.
BEGIN;
UPDATE storage.buckets SET public=false, file_size_limit=5242880, allowed_mime_types=ARRAY['text/plain','application/pdf','application/vnd.openxmlformats-officedocument.wordprocessingml.document','application/vnd.openxmlformats-officedocument.spreadsheetml.sheet','image/png','image/jpeg'] WHERE id='documentos-juridicos';
REVOKE ALL ON public.expedientes, public.expediente_asignaciones, public.mj_registros FROM anon, PUBLIC;
REVOKE TRUNCATE, TRIGGER, REFERENCES ON public.expedientes, public.expediente_asignaciones, public.mj_registros FROM authenticated;
COMMIT;
SELECT id, public, file_size_limit, allowed_mime_types FROM storage.buckets WHERE id='documentos-juridicos';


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
