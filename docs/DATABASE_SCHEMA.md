# PlantCare — Database Schema & Relationships (Supabase PostgreSQL)

## 1. Design Principles

- **MVP-Focused:** Only four core tables are needed to support every screen without unnecessary complexity.
- **User Isolation via RLS:** Every table stores `user_id` (referencing `auth.users`) so Supabase Row Level Security (RLS) guarantees a user can only access their own data.
- **Snapshot Integrity:** Each scan in `plant_scans` preserves the diagnosis, confidence, health score, and image at the time of scanning, so historical records never break if a plant is renamed later.

---

## 2. Entity-Relationship Diagram

```mermaid
erDiagram
    AUTH_USERS ||--|| PROFILES : "1-to-1 profile"
    PROFILES ||--o{ PLANTS : "owns 0..N"
    PROFILES ||--o{ PLANT_SCANS : "performs 0..N"
    PLANTS ||--o{ PLANT_SCANS : "has 0..N scan history"
    PLANT_SCANS ||--o| PLANT_ALERTS : "triggers 0..1 alert"
    PLANTS ||--o{ PLANT_ALERTS : "receives 0..N alerts"

    PROFILES {
        uuid id PK "FK -> auth.users.id"
        text full_name
        text avatar_url
        timestamptz created_at
        timestamptz updated_at
    }

    PLANTS {
        uuid id PK
        uuid user_id FK "-> profiles.id"
        text nickname
        text species_name
        text scientific_name
        text location
        text cover_image_path
        text latest_health_status "healthy | warning | critical"
        int latest_health_score "0-100"
        timestamptz last_scanned_at
        timestamptz created_at
        timestamptz updated_at
    }

    PLANT_SCANS {
        uuid id PK
        uuid user_id FK "-> profiles.id"
        uuid plant_id FK "-> plants.id (nullable)"
        text image_path "Storage path"
        text identified_species
        numeric identification_confidence "0-100"
        int health_score "0-100"
        text diagnosis_name "e.g. Healthy, Root Rot (Early)"
        text severity "healthy | warning | critical"
        jsonb recommendations "Array of treatment steps"
        text analysis_source "mock | ai_v1"
        timestamptz scanned_at
        timestamptz created_at
    }

    PLANT_ALERTS {
        uuid id PK
        uuid user_id FK "-> profiles.id"
        uuid plant_id FK "-> plants.id"
        uuid scan_id FK "-> plant_scans.id"
        text title
        text severity "warning | critical"
        boolean is_resolved
        timestamptz resolved_at
        timestamptz created_at
    }
```

---

## 3. Table Relationships Explained (Plain English)

1. **`auth.users` ↔ `profiles` (1-to-1)**
   - Supabase Auth manages login credentials in its internal `auth.users` table.
   - `profiles` stores app-friendly user info (`full_name`, `avatar_url`) using the exact same `id`. A database trigger automatically creates a `profiles` row when a user signs up.
2. **`profiles` → `plants` (1-to-Many)**
   - One user can register many plants (`Monstera`, `Pothos`, `Fiddle Leaf Fig`, etc.).
   - Deleting a user cascades and removes their plants.
3. **`plants` → `plant_scans` (1-to-Many)**
   - One plant can have many scans over time, powering the **Plant Details → Health History** timeline.
   - `plant_id` can be nullable initially if a user scans a quick photo before assigning it to a registered plant (or auto-creates a plant on save).
   - Deleting a plant sets `plant_id` to `NULL` (or cascades—for MVP we use `ON DELETE SET NULL` or `CASCADE`; `CASCADE` keeps orphan scans out of `My Plants`, while `SET NULL` preserves scan history. Below we use `ON DELETE SET NULL` so historical scans remain in **Scan History** unless explicitly deleted).
4. **`plant_scans` → `plant_alerts` (1-to-0/1) & `plants` → `plant_alerts` (1-to-Many)**
   - Whenever a scan returns `severity = 'warning'` or `'critical'`, the backend inserts an active `plant_alerts` row (`is_resolved = false`).
   - Users can mark an alert as resolved once treated (or it auto-resolves on a subsequent healthy scan).
   - Home Dashboard's **Alerts** counter simply counts unresolved rows in `plant_alerts`.

---

## 4. PostgreSQL Schema (SQL Migration)

```sql
-- Enable UUID generation
create extension if not exists "pgcrypto";

-- 1. Profiles (1-to-1 with auth.users)
create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text,
  avatar_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 2. Registered Plants (My Plants)
create table public.plants (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  nickname text not null,
  species_name text not null,
  scientific_name text,
  location text,
  cover_image_path text,
  latest_health_status text not null default 'healthy'
    check (latest_health_status in ('healthy', 'warning', 'critical')),
  latest_health_score integer not null default 100
    check (latest_health_score between 0 and 100),
  last_scanned_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 3. Plant Scans (Recent Scans, Analysis Results, Scan History)
create table public.plant_scans (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  plant_id uuid references public.plants(id) on delete set null,
  image_path text not null,
  identified_species text not null,
  identification_confidence numeric(5,2) not null
    check (identification_confidence between 0 and 100),
  health_score integer not null
    check (health_score between 0 and 100),
  diagnosis_name text not null,
  severity text not null
    check (severity in ('healthy', 'warning', 'critical')),
  recommendations jsonb not null default '[]'::jsonb,
  analysis_source text not null default 'mock'
    check (analysis_source in ('mock', 'ai_v1')),
  scanned_at timestamptz not null default now(),
  created_at timestamptz not null default now()
);

-- 4. Disease Alerts (Active & Resolved Alerts)
create table public.plant_alerts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  plant_id uuid references public.plants(id) on delete cascade,
  scan_id uuid not null unique references public.plant_scans(id) on delete cascade,
  title text not null,
  severity text not null check (severity in ('warning', 'critical')),
  is_resolved boolean not null default false,
  resolved_at timestamptz,
  created_at timestamptz not null default now()
);

-- Indexes for fast Dashboard, History, and Plant Details queries
create index idx_plants_user_id on public.plants(user_id);
create index idx_plant_scans_user_scanned_at on public.plant_scans(user_id, scanned_at desc);
create index idx_plant_scans_plant_id on public.plant_scans(plant_id, scanned_at desc);
create index idx_plant_scans_severity on public.plant_scans(user_id, severity);
create index idx_plant_alerts_user_unresolved on public.plant_alerts(user_id, is_resolved);
```

---

## 5. Row Level Security (RLS) & Storage Bucket Design

### 5.1 Row Level Security Policies

RLS ensures that even if someone has your public Supabase `anon` key, PostgreSQL refuses any read or write where `auth.uid()` does not match `user_id`:

```sql
alter table public.profiles enable row level security;
alter table public.plants enable row level security;
alter table public.plant_scans enable row level security;
alter table public.plant_alerts enable row level security;

-- Profiles: users can view and update only their own profile
create policy "Users can view own profile"
  on public.profiles for select using (auth.uid() = id);
create policy "Users can update own profile"
  on public.profiles for update using (auth.uid() = id);

-- Plants: full CRUD scoped to owner
create policy "Users manage own plants"
  on public.plants for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- Plant Scans: full CRUD scoped to owner
create policy "Users manage own scans"
  on public.plant_scans for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- Plant Alerts: full CRUD scoped to owner
create policy "Users manage own alerts"
  on public.plant_alerts for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);
```

### 5.2 Supabase Storage Structure

- **Bucket Name:** `plant-images` (set to **Private**)
- **Path Convention:** `{user_id}/{scan_id}.jpg`
- **Storage Policy:** Users can only upload, read, and delete objects inside their own `{user_id}/` folder (`(storage.foldername(name))[1] = auth.uid()::text`).
