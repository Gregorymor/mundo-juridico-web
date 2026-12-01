-- Mundo Jurídico: diagnóstico de solo lectura. No devuelve registros de clientes.
-- Ejecutar en SQL Editor de Supabase; revisar resultados antes de diseñar migraciones.
select table_name, column_name, data_type, is_nullable, column_default
from information_schema.columns where table_schema='public'
and table_name in ('expedientes','clientes','documentos','agenda','tareas','expediente_abogados','asignaciones','perfiles')
order by table_name, ordinal_position;
select tablename, policyname, roles, cmd, qual, with_check
from pg_policies where schemaname='public' or (schemaname='storage' and tablename='objects')
order by schemaname, tablename, policyname;
select c.relname, c.relrowsecurity, c.relforcerowsecurity
from pg_class c join pg_namespace n on n.oid=c.relnamespace
where n.nspname='public' and c.relkind='r';
select id, public, file_size_limit, allowed_mime_types
from storage.buckets where id='documentos-juridicos';
select conrelid::regclass as tabla, conname, pg_get_constraintdef(oid) as definicion
from pg_constraint where connamespace='public'::regnamespace order by 1,2;
