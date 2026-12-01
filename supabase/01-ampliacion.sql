begin;
alter table public.expedientes add column if not exists materia text;
create table public.mj_registros (
 id uuid primary key default gen_random_uuid(),
 propietario uuid not null default auth.uid() references auth.users(id),
 tipo text not null check(tipo in ('cliente','agenda','tarea','escrito')),
 datos jsonb not null default '{}'::jsonb,
 creado_en timestamptz not null default now()
);
alter table public.mj_registros enable row level security;
revoke all on public.mj_registros from anon, authenticated;
grant select, insert, update, delete on public.mj_registros to authenticated;
create policy mj_registros_propios on public.mj_registros for all to authenticated
using (propietario=auth.uid() and auth.jwt()->'app_metadata'->>'app_role' in ('admin','abogado'))
with check (propietario=auth.uid() and auth.jwt()->'app_metadata'->>'app_role' in ('admin','abogado'));
commit;
