-- =====================================================================
-- Gestor de Equipo · Fútbol Sala — esquema Supabase
-- =====================================================================
-- Cópialo entero, pégalo en Supabase → SQL Editor → New query → Run.
-- Es idempotente: puedes volverlo a ejecutar sin romper nada.
-- Al final, añade tu email en la tabla `admins` (paso 6 de la guía).
-- =====================================================================

-- ---------- Tabla de administradores ----------
create table if not exists public.admins (
  email text primary key,
  added_at timestamptz not null default now()
);

-- Función que dice si el usuario actual es admin (bypassa RLS con definer)
create or replace function public.is_admin() returns boolean
  language sql stable security definer set search_path = public as $$
  select exists(
    select 1 from public.admins
    where lower(email) = lower(coalesce(auth.jwt() ->> 'email',''))
  )
$$;

-- Permite que anónimos y usuarios logueados invoquen la función
grant execute on function public.is_admin() to anon, authenticated;

-- ---------- Tablas de datos (patrón id + jsonb + audit) ----------
create table if not exists public.players (
  id uuid primary key default gen_random_uuid(),
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  updated_by text default (auth.jwt() ->> 'email')
);

create table if not exists public.matches (
  id uuid primary key default gen_random_uuid(),
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  updated_by text default (auth.jwt() ->> 'email')
);

create table if not exists public.league_results (
  id uuid primary key default gen_random_uuid(),
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  updated_by text default (auth.jwt() ->> 'email')
);

create table if not exists public.transactions (
  id uuid primary key default gen_random_uuid(),
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  updated_by text default (auth.jwt() ->> 'email')
);

create table if not exists public.app_config (
  id int primary key default 1,
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  updated_by text default (auth.jwt() ->> 'email'),
  constraint app_config_singleton check (id = 1)
);

create table if not exists public.changelog (
  id uuid primary key default gen_random_uuid(),
  entity text not null,
  entity_id uuid,
  action text not null,
  summary text,
  by_email text default (auth.jwt() ->> 'email'),
  at timestamptz not null default now()
);
create index if not exists changelog_at_idx on public.changelog(at desc);

-- Fila por defecto de configuración (una y sólo una)
insert into public.app_config (id, data) values (1, jsonb_build_object(
  'teamName',   'Mi Equipo FS',
  'shortName',  '',
  'logo',       '',
  'league',     'Liga Local',
  'season',     '2025-2026'
)) on conflict (id) do nothing;

-- ---------- Trigger para mantener updated_at / updated_by ----------
create or replace function public.touch_row() returns trigger
  language plpgsql as $$
begin
  new.updated_at := now();
  new.updated_by := coalesce(auth.jwt() ->> 'email', new.updated_by);
  return new;
end $$;

do $$
declare t text;
begin
  foreach t in array array['players','matches','league_results','transactions','app_config']
  loop
    execute format('drop trigger if exists trg_touch on public.%I', t);
    execute format('create trigger trg_touch before update on public.%I for each row execute function public.touch_row()', t);
  end loop;
end $$;

-- ---------- Row Level Security ----------
alter table public.admins          enable row level security;
alter table public.players         enable row level security;
alter table public.matches         enable row level security;
alter table public.league_results  enable row level security;
alter table public.transactions    enable row level security;
alter table public.app_config      enable row level security;
alter table public.changelog       enable row level security;

-- admins: sólo el propio admin puede leer / escribir la lista
drop policy if exists "admin manages admins" on public.admins;
create policy "admin manages admins" on public.admins
  for all using (public.is_admin()) with check (public.is_admin());

-- players / matches / league_results / transactions / app_config
-- ---> lectura pública (cualquiera, incluso sin login) + escritura sólo admin
do $$
declare t text;
begin
  foreach t in array array['players','matches','league_results','transactions','app_config']
  loop
    execute format('drop policy if exists "read all" on public.%I', t);
    execute format('create policy "read all" on public.%I for select using (true)', t);

    execute format('drop policy if exists "admin write" on public.%I', t);
    execute format('create policy "admin write" on public.%I for all using (public.is_admin()) with check (public.is_admin())', t);
  end loop;
end $$;

-- changelog: lectura pública (historial visible para todos), insert sólo admin
drop policy if exists "read all" on public.changelog;
create policy "read all" on public.changelog for select using (true);
drop policy if exists "admin insert" on public.changelog;
create policy "admin insert" on public.changelog for insert with check (public.is_admin());

-- ---------- Realtime (broadcast de cambios a los clientes) ----------
do $$
begin
  begin alter publication supabase_realtime add table public.players;         exception when duplicate_object then null; end;
  begin alter publication supabase_realtime add table public.matches;         exception when duplicate_object then null; end;
  begin alter publication supabase_realtime add table public.league_results;  exception when duplicate_object then null; end;
  begin alter publication supabase_realtime add table public.transactions;    exception when duplicate_object then null; end;
  begin alter publication supabase_realtime add table public.app_config;      exception when duplicate_object then null; end;
  begin alter publication supabase_realtime add table public.changelog;       exception when duplicate_object then null; end;
end $$;

-- =====================================================================
-- ÚLTIMO PASO: registra tu email como administrador.
-- Ejecuta esto CAMBIANDO el email al tuyo:
-- =====================================================================
insert into public.admins (email) values ('jordiescoda07@gmail.com')
  on conflict (email) do nothing;
