-- Enable required extensions
create extension if not exists "pgcrypto";
create extension if not exists "uuid-ossp";

-- ─────────────────────────────────────────
-- IDENTITY DOMAIN
-- ─────────────────────────────────────────

create type user_role as enum ('superadmin', 'trainer', 'client');
create type user_status as enum ('active', 'pending', 'suspended');
create type assignment_status as enum ('active', 'paused', 'ended');

create table users (
  id uuid primary key default gen_random_uuid(),
  email text unique not null,
  role user_role not null default 'client',
  status user_status not null default 'pending',
  stripe_customer_id text,
  expo_push_token text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table trainer_profiles (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references users(id) on delete cascade,
  bio text,
  specialties text[],
  approved_at timestamptz,
  stripe_subscription_id text,
  stripe_subscription_status text,
  seat_count int not null default 1,
  created_at timestamptz not null default now(),
  unique(user_id)
);

create table client_profiles (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references users(id) on delete cascade,
  goals text,
  experience_level text,
  injuries_encrypted bytea,        -- pgcrypto encrypted
  equipment text[],
  preferred_days int[],            -- 0=Mon … 6=Sun
  session_duration_min int,
  preferred_time text,
  created_at timestamptz not null default now(),
  unique(user_id)
);

create table trainer_client_assignments (
  id uuid primary key default gen_random_uuid(),
  trainer_id uuid not null references users(id),
  client_id uuid not null references users(id),
  status assignment_status not null default 'active',
  assigned_at timestamptz not null default now(),
  ended_at timestamptz,
  unique(trainer_id, client_id)
);

-- ─────────────────────────────────────────
-- COACHING DOMAIN
-- ─────────────────────────────────────────

create table workout_plans (
  id uuid primary key default gen_random_uuid(),
  trainer_id uuid not null references users(id),
  client_id uuid not null references users(id),
  name text not null,
  goal_type text,
  start_date date,
  duration_weeks int,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create table workouts (
  id uuid primary key default gen_random_uuid(),
  plan_id uuid not null references workout_plans(id) on delete cascade,
  week_num int not null,
  day_of_week int not null,  -- 0=Mon … 6=Sun
  label text,
  notes text,
  sort_order int not null default 0
);

create table exercises (
  id uuid primary key default gen_random_uuid(),
  created_by uuid references users(id),  -- null = platform exercise
  name text not null,
  muscle_groups text[],
  equipment text[],
  video_url text,
  instructions text,
  is_public boolean not null default true
);

create table workout_exercises (
  id uuid primary key default gen_random_uuid(),
  workout_id uuid not null references workouts(id) on delete cascade,
  exercise_id uuid not null references exercises(id),
  sets int,
  reps text,           -- "8" or "8-12" or "AMRAP"
  rpe numeric(3,1),
  rest_sec int,
  notes text,
  sort_order int not null default 0
);

create table workout_logs (
  id uuid primary key default gen_random_uuid(),
  workout_id uuid not null references workouts(id),
  client_id uuid not null references users(id),
  completed_at timestamptz,
  duration_min int,
  sets_data jsonb,   -- [{exercise_id, sets: [{reps, weight_kg, rpe}]}]
  notes text,
  created_at timestamptz not null default now()
);

create table check_ins (
  id uuid primary key default gen_random_uuid(),
  client_id uuid not null references users(id),
  trainer_id uuid not null references users(id),
  week_num int not null,
  year int not null,
  weight_kg numeric(5,2),
  mood int,            -- 1-5
  sleep_hours numeric(4,1),
  soreness int,        -- 1-5
  energy int,          -- 1-5
  notes text,
  trainer_reply text,
  trainer_replied_at timestamptz,
  submitted_at timestamptz not null default now(),
  unique(client_id, week_num, year)
);

create table progress_photos (
  id uuid primary key default gen_random_uuid(),
  client_id uuid not null references users(id),
  check_in_id uuid references check_ins(id),
  storage_path text not null,    -- private Supabase Storage path (never public URL)
  angle text,                    -- 'front' | 'side' | 'back'
  taken_at timestamptz not null default now()
);

create table measurements (
  id uuid primary key default gen_random_uuid(),
  client_id uuid not null references users(id),
  recorded_at timestamptz not null default now(),
  weight_kg numeric(5,2),
  body_fat_pct numeric(4,1),
  waist_cm numeric(5,1),
  chest_cm numeric(5,1),
  hips_cm numeric(5,1),
  notes text
);

create table messages (
  id uuid primary key default gen_random_uuid(),
  sender_id uuid not null references users(id),
  receiver_id uuid not null references users(id),
  body text,
  media_storage_path text,
  sent_at timestamptz not null default now(),
  read_at timestamptz
);

-- ─────────────────────────────────────────
-- OPERATIONS DOMAIN
-- ─────────────────────────────────────────

create table subscriptions (
  id uuid primary key default gen_random_uuid(),
  trainer_id uuid not null references users(id),
  stripe_subscription_id text unique,
  stripe_customer_id text,
  status text not null default 'trialing',
  seat_count int not null default 1,
  current_period_end timestamptz,
  trial_end timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references users(id),
  type text not null,
  payload jsonb,
  sent_at timestamptz not null default now(),
  read_at timestamptz
);

create table audit_logs (
  id uuid primary key default gen_random_uuid(),
  actor_id uuid references users(id),
  action text not null,
  target_type text,
  target_id uuid,
  metadata jsonb,
  created_at timestamptz not null default now()
);

-- ─────────────────────────────────────────
-- INDEXES
-- ─────────────────────────────────────────

create index on trainer_client_assignments(trainer_id) where status = 'active';
create index on trainer_client_assignments(client_id) where status = 'active';
create index on workout_plans(client_id) where is_active = true;
create index on workout_logs(client_id, completed_at desc);
create index on check_ins(client_id, year desc, week_num desc);
create index on messages(sender_id, receiver_id, sent_at desc);
create index on messages(receiver_id, read_at) where read_at is null;
create index on notifications(user_id, read_at) where read_at is null;
create index on audit_logs(target_type, target_id, created_at desc);
