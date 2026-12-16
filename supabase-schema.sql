-- SNOWVERSE: esquema inicial para Supabase.
-- Ejecuta en Supabase Dashboard > SQL Editor DESPUÉS de crear tu proyecto.
-- Antes de publicar, crea tu usuario administrador en Authentication > Users.

create table if not exists public.universes (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  slug text not null unique,
  title text not null,
  description text not null default '',
  genre text not null default '',
  emoji text not null default '✦',
  theme jsonb not null default '{}'::jsonb,
  content jsonb not null default '{}'::jsonb,
  published boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists universes_published_idx on public.universes (published);
create index if not exists universes_owner_idx on public.universes (owner_id);

alter table public.universes enable row level security;

-- Cualquier visitante puede leer únicamente universos publicados.
-- La administradora puede leer también sus borradores.
drop policy if exists "Public can read published universes; owner reads own" on public.universes;
create policy "Public can read published universes; owner reads own"
on public.universes for select
to anon, authenticated
using (published = true or auth.uid() = owner_id);

-- Solo la cuenta propietaria puede crear, editar o borrar sus universos.
drop policy if exists "Owner can insert universes" on public.universes;
create policy "Owner can insert universes"
on public.universes for insert
to authenticated
with check (auth.uid() = owner_id);

drop policy if exists "Owner can update universes" on public.universes;
create policy "Owner can update universes"
on public.universes for update
to authenticated
using (auth.uid() = owner_id)
with check (auth.uid() = owner_id);

drop policy if exists "Owner can delete universes" on public.universes;
create policy "Owner can delete universes"
on public.universes for delete
to authenticated
using (auth.uid() = owner_id);

-- Bucket público para que los visitantes vean las imágenes de AU publicados.
-- Las rutas de subida deben empezar con el UUID de la administradora: <auth.uid()>/...
insert into storage.buckets (id, name, public)
values ('snowverse-assets', 'snowverse-assets', true)
on conflict (id) do update set public = true;

-- Solo la administradora autenticada puede subir archivos dentro de su carpeta.
drop policy if exists "Owner uploads Snowverse assets" on storage.objects;
create policy "Owner uploads Snowverse assets"
on storage.objects for insert
to authenticated
with check (
  bucket_id = 'snowverse-assets'
  and (storage.foldername(name))[1] = auth.uid()::text
);

drop policy if exists "Owner updates Snowverse assets" on storage.objects;
create policy "Owner updates Snowverse assets"
on storage.objects for update
to authenticated
using (
  bucket_id = 'snowverse-assets'
  and (storage.foldername(name))[1] = auth.uid()::text
)
with check (
  bucket_id = 'snowverse-assets'
  and (storage.foldername(name))[1] = auth.uid()::text
);

drop policy if exists "Owner deletes Snowverse assets" on storage.objects;
create policy "Owner deletes Snowverse assets"
on storage.objects for delete
to authenticated
using (
  bucket_id = 'snowverse-assets'
  and (storage.foldername(name))[1] = auth.uid()::text
);

-- NOTAS DE SEGURIDAD:
-- 1) Activa RLS en toda tabla nueva expuesta al navegador.
-- 2) Usa solo la publishable/anon key en el frontend.
-- 3) Nunca incluyas service_role/secret keys en HTML o JavaScript del navegador.
-- 4) Revisa las políticas de Storage por separado: no heredan las políticas de universes.
