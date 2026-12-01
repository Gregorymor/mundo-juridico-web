-- Ejecutar en SQL Editor tras revisar el alcance. No elimina archivos.
BEGIN;
UPDATE storage.buckets SET public=false, file_size_limit=5242880, allowed_mime_types=ARRAY['text/plain','application/pdf','application/vnd.openxmlformats-officedocument.wordprocessingml.document','application/vnd.openxmlformats-officedocument.spreadsheetml.sheet','image/png','image/jpeg'] WHERE id='documentos-juridicos';
REVOKE ALL ON public.expedientes, public.expediente_asignaciones, public.mj_registros FROM anon, PUBLIC;
REVOKE TRUNCATE, TRIGGER, REFERENCES ON public.expedientes, public.expediente_asignaciones, public.mj_registros FROM authenticated;
COMMIT;
SELECT id, public, file_size_limit, allowed_mime_types FROM storage.buckets WHERE id='documentos-juridicos';
