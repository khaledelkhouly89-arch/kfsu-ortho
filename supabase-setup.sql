-- =====================================================================
--  KFSU Orthopedic & Trauma Surgery — Patient Registry database
--  Run this ONCE in Supabase:  SQL Editor  →  New query  →  paste  →  Run
--  Safe to re-run (uses IF NOT EXISTS / OR REPLACE).
-- =====================================================================

create extension if not exists pgcrypto;

-- ---------- Medical record number (MRN) sequence: KFS-ORT-2026-00001 ----------
create sequence if not exists public.mrn_seq start 1;

-- ---------- PATIENTS ----------
create table if not exists public.patients (
  id               uuid primary key default gen_random_uuid(),
  mrn              text unique,
  name             text not null,
  national_id      text,
  dob              date,
  age              int  check (age is null or (age >= 0 and age <= 120)),
  sex              text,
  phone            text,
  alt_phone        text,
  district         text,
  address          text,
  admission_type   text,
  referral         text,
  joints           text[] not null default '{}',
  laterality       text,
  ao_code          text,
  mechanism        text,
  diagnosis        text,
  unit             text,
  consultant       text,
  pain_vas         int  check (pain_vas is null or (pain_vas between 0 and 10)),
  triage           text,
  red_flags        text[] not null default '{}',
  imaging          text[] not null default '{}',
  comorbidities    text[] not null default '{}',
  notes            text,
  status           text not null default 'New',
  created_at       timestamptz not null default now(),
  created_by       uuid default auth.uid(),
  created_by_email text default (auth.jwt() ->> 'email'),
  updated_at       timestamptz not null default now(),
  updated_by_email text default (auth.jwt() ->> 'email')
);

create index if not exists patients_national_id_idx on public.patients (national_id);
create index if not exists patients_phone_idx       on public.patients (phone);
create index if not exists patients_created_idx     on public.patients (created_at desc);

-- ---------- VISITS / FOLLOW-UP TIMELINE ----------
create table if not exists public.visits (
  id           uuid primary key default gen_random_uuid(),
  patient_id   uuid not null references public.patients(id) on delete cascade,
  visit_date   date not null default current_date,
  type         text not null default 'Follow-up',
  note         text,
  author_email text default (auth.jwt() ->> 'email'),
  created_at   timestamptz not null default now()
);
create index if not exists visits_patient_idx on public.visits (patient_id, visit_date desc);

-- ---------- OPERATIVE LIST BOOKINGS ----------
create table if not exists public.or_bookings (
  id           uuid primary key default gen_random_uuid(),
  patient_id   uuid not null references public.patients(id) on delete cascade,
  op_date      date not null,
  theatre      text,
  order_no     int  not null default 1,
  procedure    text not null,
  side         text,
  surgeon      text,
  anesthesia   text,
  implant      text,
  status       text not null default 'Scheduled',
  notes        text,
  created_by_email text default (auth.jwt() ->> 'email'),
  created_at   timestamptz not null default now()
);
create index if not exists or_bookings_date_idx on public.or_bookings (op_date, theatre, order_no);

-- ---------- Triggers: MRN + updated_at ----------
create or replace function public.set_patient_mrn() returns trigger
language plpgsql as $$
begin
  if new.mrn is null or new.mrn = '' then
    new.mrn := 'KFS-ORT-' || to_char(now(), 'YYYY') || '-' || lpad(nextval('public.mrn_seq')::text, 5, '0');
  end if;
  return new;
end $$;

drop trigger if exists trg_patient_mrn on public.patients;
create trigger trg_patient_mrn before insert on public.patients
  for each row execute function public.set_patient_mrn();

create or replace function public.touch_patient() returns trigger
language plpgsql as $$
begin
  new.updated_at := now();
  new.updated_by_email := coalesce(auth.jwt() ->> 'email', new.updated_by_email);
  new.mrn := old.mrn;               -- MRN can never be changed
  new.created_at := old.created_at; -- nor the registration time
  return new;
end $$;

drop trigger if exists trg_patient_touch on public.patients;
create trigger trg_patient_touch before update on public.patients
  for each row execute function public.touch_patient();

-- ---------- SECURITY: only signed-in staff can see or change anything ----------
alter table public.patients    enable row level security;
alter table public.visits      enable row level security;
alter table public.or_bookings enable row level security;

drop policy if exists "staff full access" on public.patients;
drop policy if exists "staff full access" on public.visits;
drop policy if exists "staff full access" on public.or_bookings;

create policy "staff full access" on public.patients
  for all to authenticated using (true) with check (true);
create policy "staff full access" on public.visits
  for all to authenticated using (true) with check (true);
create policy "staff full access" on public.or_bookings
  for all to authenticated using (true) with check (true);

-- Anonymous (not logged-in) visitors get nothing.
revoke all on public.patients, public.visits, public.or_bookings from anon;
grant select, insert, update, delete on public.patients, public.visits, public.or_bookings to authenticated;
grant usage, select on sequence public.mrn_seq to authenticated;
