-- NEON LIVE schema. Run in Supabase > SQL Editor.
create extension if not exists pgcrypto;

create table if not exists public.events (
  id uuid primary key default gen_random_uuid(),
  title text not null check (char_length(title) between 1 and 160),
  description text,
  event_date timestamptz not null,
  venue text not null,
  capacity integer not null default 100 check (capacity > 0),
  price numeric(10,2) not null default 0 check (price >= 0),
  status text not null default 'draft' check (status in ('published','draft','cancelled')),
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now()
);

create table if not exists public.event_admins (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

create table if not exists public.event_registrations (
  id uuid primary key default gen_random_uuid(),
  event_id uuid not null references public.events(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  full_name text not null check (char_length(full_name) between 1 and 120),
  email text,
  phone text,
  status text not null default 'pending' check (status in ('pending','confirmed','cancelled')),
  created_at timestamptz not null default now(),
  unique(event_id,user_id)
);

create index if not exists events_event_date_idx on public.events(event_date);
create index if not exists registrations_event_id_idx on public.event_registrations(event_id);
create index if not exists registrations_user_id_idx on public.event_registrations(user_id);

create or replace function public.is_event_admin()
returns boolean language sql stable security definer set search_path = public
as $$ select exists(select 1 from public.event_admins where user_id = auth.uid()); $$;

create or replace function public.enforce_event_capacity()
returns trigger language plpgsql security definer set search_path = public
as $$
declare max_capacity integer; current_count integer;
begin
  if new.status <> 'cancelled' then
    select capacity into max_capacity from public.events where id = new.event_id for update;
    select count(*) into current_count from public.event_registrations
      where event_id = new.event_id and status <> 'cancelled'
      and (tg_op = 'INSERT' or id <> new.id);
    if current_count >= max_capacity then raise exception 'อีเวนต์นี้เต็มแล้ว'; end if;
  end if;
  return new;
end; $$;

drop trigger if exists event_registration_capacity on public.event_registrations;
create trigger event_registration_capacity before insert or update of event_id,status
on public.event_registrations for each row execute function public.enforce_event_capacity();

alter table public.events enable row level security;
alter table public.event_admins enable row level security;
alter table public.event_registrations enable row level security;

drop policy if exists "Public can view published events" on public.events;
create policy "Public can view published events" on public.events for select using (status='published' or public.is_event_admin());
drop policy if exists "Admins manage events" on public.events;
create policy "Admins manage events" on public.events for all using (public.is_event_admin()) with check (public.is_event_admin());

drop policy if exists "Users read own admin role" on public.event_admins;
create policy "Users read own admin role" on public.event_admins for select using (user_id=auth.uid() or public.is_event_admin());
drop policy if exists "Admins manage admin list" on public.event_admins;
create policy "Admins manage admin list" on public.event_admins for all using (public.is_event_admin()) with check (public.is_event_admin());

drop policy if exists "Users read own registrations and admins read all" on public.event_registrations;
create policy "Users read own registrations and admins read all" on public.event_registrations for select using (user_id=auth.uid() or public.is_event_admin());
drop policy if exists "Users register themselves" on public.event_registrations;
create policy "Users register themselves" on public.event_registrations for insert with check (user_id=auth.uid() and status='pending');
drop policy if exists "Admins update registrations" on public.event_registrations;
create policy "Admins update registrations" on public.event_registrations for update using (public.is_event_admin()) with check (public.is_event_admin());

-- Optional: after creating your account in Authentication > Users, replace UUID below and run:
-- insert into public.event_admins(user_id) values ('YOUR_AUTH_USER_UUID');
