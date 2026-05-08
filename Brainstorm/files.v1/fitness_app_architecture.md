# MRAS.AI — Full Stack Architecture Spec

> App name: **MRAS.AI** — Movement · Recovery · Accountability · Strength
>
> Reference document for VSCode development. Covers stack decisions, monorepo structure, database schema, Row Level Security policies, edge functions, and local dev setup.

---

## Stack decisions

| Layer | Technology | Why |
|---|---|---|
| iOS client | Expo (React Native) | Lightest path to iOS without Swift. JS/TS throughout. VSCode-native. |
| Web (trainer + admin) | SvelteKit | Lightest web framework — compiles to vanilla JS, no virtual DOM, minimal bundle |
| Backend platform | Supabase | PostgreSQL + Auth + Realtime + Storage + Edge Functions in one platform. No separate API server at MVP. |
| Database | PostgreSQL (via Supabase) | Row Level Security enforces RBAC at the database layer — security is structural, not bolt-on |
| Auth | Supabase Auth | JWT-based, integrated with RLS. No separate auth service needed. |
| Real-time / chat | Supabase Realtime | WebSocket channels over PostgreSQL. Built in, zero extra infra. |
| File storage | Supabase Storage | S3-compatible, private buckets, signed URL generation built in |
| Edge functions | Deno (Supabase) | Stripe webhooks, seat billing updates, push notification dispatch |
| Payments | Stripe | Metered billing — $9.99 base + $1.99/seat per trainer |
| Push notifications | Expo Push → APNs | Expo handles APNs certificate complexity. Single SDK for iOS. |
| Local dev | Docker Compose (Supabase CLI) | Full Supabase stack locally. No cloud dependency during development. |

---

## Monorepo structure

```
mras-ai/
├── apps/
│   ├── mobile/                   # Expo React Native — iOS client
│   │   ├── app/                  # Expo Router screens (file-based routing)
│   │   │   ├── (auth)/
│   │   │   │   ├── invite.tsx    # Invite accept screen
│   │   │   │   ├── signup.tsx    # Account creation
│   │   │   │   └── onboarding/   # Steps 3–7 (goals, experience, etc.)
│   │   │   ├── (client)/
│   │   │   │   ├── index.tsx     # Today view
│   │   │   │   ├── workout/      # Workout execution screens
│   │   │   │   ├── checkin/      # Weekly check-in flow
│   │   │   │   ├── progress/     # Progress dashboard
│   │   │   │   └── chat/         # Trainer chat
│   │   │   └── _layout.tsx
│   │   ├── components/           # Shared UI components
│   │   ├── hooks/                # Custom React hooks
│   │   ├── lib/
│   │   │   ├── supabase.ts       # Supabase client init
│   │   │   └── notifications.ts  # Expo Push setup
│   │   ├── types/                # TypeScript types (generated from DB schema)
│   │   ├── app.json
│   │   └── package.json
│   │
│   └── web/                      # SvelteKit — trainer + admin panels
│       ├── src/
│       │   ├── routes/
│       │   │   ├── (admin)/      # Superadmin routes
│       │   │   │   ├── +layout.svelte
│       │   │   │   ├── dashboard/
│       │   │   │   ├── users/
│       │   │   │   ├── revenue/
│       │   │   │   └── moderation/
│       │   │   ├── (trainer)/    # Trainer routes
│       │   │   │   ├── +layout.svelte
│       │   │   │   ├── clients/
│       │   │   │   ├── clients/[id]/
│       │   │   │   ├── clients/[id]/plan/
│       │   │   │   ├── clients/[id]/checkins/
│       │   │   │   ├── billing/
│       │   │   │   └── settings/
│       │   │   ├── auth/
│       │   │   │   ├── login/
│       │   │   │   └── signup/
│       │   │   └── +layout.svelte
│       │   ├── lib/
│       │   │   ├── supabase.ts   # Supabase client (browser + server)
│       │   │   ├── stripe.ts     # Stripe client
│       │   │   └── stores/       # Svelte stores for auth state
│       │   └── components/       # Shared Svelte components
│       ├── static/
│       ├── svelte.config.js
│       └── package.json
│
├── supabase/
│   ├── migrations/               # Versioned SQL migration files
│   │   ├── 20260101000000_initial_schema.sql
│   │   ├── 20260101000001_rls_policies.sql
│   │   └── 20260101000002_seed_exercises.sql
│   ├── functions/                # Deno edge functions
│   │   ├── stripe-webhook/
│   │   │   └── index.ts
│   │   ├── add-client-seat/
│   │   │   └── index.ts
│   │   ├── remove-client-seat/
│   │   │   └── index.ts
│   │   └── send-push-notification/
│   │       └── index.ts
│   ├── seed.sql
│   └── config.toml
│
├── .vscode/
│   ├── extensions.json           # Recommended extensions
│   ├── settings.json             # Workspace settings
│   └── launch.json               # Debug configs
│
├── docker-compose.yml            # Local Supabase (via Supabase CLI)
├── .env.example
├── .cursorrules
├── turbo.json                    # Turborepo config (optional, for monorepo tasks)
└── package.json                  # Root workspace
```

---

## PostgreSQL schema — full migration

```sql
-- 20260101000000_initial_schema.sql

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
  -- Encrypted sensitive fields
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
  created_by uuid references users(id),  -- null = platform exercise, uuid = trainer custom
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
  angle text,                     -- 'front' | 'side' | 'back'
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
  media_storage_path text,   -- private storage path if media message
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
  status text not null default 'trialing',  -- trialing | active | past_due | cancelled
  seat_count int not null default 1,
  current_period_end timestamptz,
  trial_end timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references users(id),
  type text not null,       -- 'workout_reminder' | 'checkin_due' | 'trainer_message' | 'low_adherence'
  payload jsonb,
  sent_at timestamptz not null default now(),
  read_at timestamptz
);

create table audit_logs (
  id uuid primary key default gen_random_uuid(),
  actor_id uuid references users(id),
  action text not null,         -- 'viewed_client_profile' | 'exported_data' | 'approved_trainer'
  target_type text,             -- 'client_profile' | 'progress_photo' | 'check_in'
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
```

---

## Row Level Security policies

```sql
-- 20260101000001_rls_policies.sql
-- Enable RLS on all tables
alter table users enable row level security;
alter table trainer_profiles enable row level security;
alter table client_profiles enable row level security;
alter table trainer_client_assignments enable row level security;
alter table workout_plans enable row level security;
alter table workouts enable row level security;
alter table workout_exercises enable row level security;
alter table workout_logs enable row level security;
alter table check_ins enable row level security;
alter table progress_photos enable row level security;
alter table measurements enable row level security;
alter table messages enable row level security;
alter table subscriptions enable row level security;
alter table notifications enable row level security;
alter table audit_logs enable row level security;

-- Helper: get current user's role
create or replace function current_user_role()
returns user_role language sql security definer stable as $$
  select role from users where id = auth.uid()
$$;

-- Helper: check if trainer has access to client
create or replace function trainer_has_client(p_trainer_id uuid, p_client_id uuid)
returns boolean language sql security definer stable as $$
  select exists (
    select 1 from trainer_client_assignments
    where trainer_id = p_trainer_id
    and client_id = p_client_id
    and status = 'active'
  )
$$;

-- USERS: users see themselves, trainers see their clients, superadmin sees all
create policy "users_select" on users for select using (
  id = auth.uid()
  or current_user_role() = 'superadmin'
  or (
    current_user_role() = 'trainer'
    and trainer_has_client(auth.uid(), id)
  )
);

-- CLIENT PROFILES: client sees own, trainer sees assigned clients only, superadmin all
create policy "client_profiles_select" on client_profiles for select using (
  user_id = auth.uid()
  or current_user_role() = 'superadmin'
  or (
    current_user_role() = 'trainer'
    and trainer_has_client(auth.uid(), user_id)
  )
);

create policy "client_profiles_update" on client_profiles for update using (
  user_id = auth.uid()
);

-- WORKOUT PLANS: trainer sees plans they created, client sees their own
create policy "workout_plans_select" on workout_plans for select using (
  client_id = auth.uid()
  or trainer_id = auth.uid()
  or current_user_role() = 'superadmin'
);

create policy "workout_plans_insert" on workout_plans for insert with check (
  trainer_id = auth.uid()
  and trainer_has_client(auth.uid(), client_id)
);

create policy "workout_plans_update" on workout_plans for update using (
  trainer_id = auth.uid()
);

-- WORKOUT LOGS: client inserts their own, trainer reads for assigned clients
create policy "workout_logs_select" on workout_logs for select using (
  client_id = auth.uid()
  or (
    current_user_role() = 'trainer'
    and trainer_has_client(auth.uid(), client_id)
  )
  or current_user_role() = 'superadmin'
);

create policy "workout_logs_insert" on workout_logs for insert with check (
  client_id = auth.uid()
);

-- CHECK-INS: client inserts/reads own, trainer reads assigned clients and updates trainer_reply
create policy "check_ins_select" on check_ins for select using (
  client_id = auth.uid()
  or trainer_id = auth.uid()
  or current_user_role() = 'superadmin'
);

create policy "check_ins_insert" on check_ins for insert with check (
  client_id = auth.uid()
);

create policy "check_ins_trainer_reply" on check_ins for update using (
  trainer_id = auth.uid()
  and trainer_has_client(auth.uid(), client_id)
);

-- PROGRESS PHOTOS: client inserts own, trainer reads assigned clients only
create policy "progress_photos_select" on progress_photos for select using (
  client_id = auth.uid()
  or (
    current_user_role() = 'trainer'
    and trainer_has_client(auth.uid(), client_id)
  )
  or current_user_role() = 'superadmin'
);

create policy "progress_photos_insert" on progress_photos for insert with check (
  client_id = auth.uid()
);

-- MESSAGES: sender or receiver can read/insert
create policy "messages_select" on messages for select using (
  sender_id = auth.uid() or receiver_id = auth.uid()
);

create policy "messages_insert" on messages for insert with check (
  sender_id = auth.uid()
);

-- SUBSCRIPTIONS: trainer sees own, superadmin sees all
create policy "subscriptions_select" on subscriptions for select using (
  trainer_id = auth.uid()
  or current_user_role() = 'superadmin'
);

-- NOTIFICATIONS: users see only their own
create policy "notifications_select" on notifications for select using (
  user_id = auth.uid()
);

-- AUDIT LOGS: superadmin only
create policy "audit_logs_select" on audit_logs for select using (
  current_user_role() = 'superadmin'
);
```

---

## Edge functions

### stripe-webhook

Handles `customer.subscription.updated`, `invoice.payment_failed`, `invoice.paid`.

```typescript
// supabase/functions/stripe-webhook/index.ts
import Stripe from 'https://esm.sh/stripe@14'
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'

const stripe = new Stripe(Deno.env.get('STRIPE_SECRET_KEY')!)
const supabase = createClient(
  Deno.env.get('SUPABASE_URL')!,
  Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!
)

Deno.serve(async (req) => {
  const sig = req.headers.get('stripe-signature')!
  const body = await req.text()
  const event = stripe.webhooks.constructEvent(body, sig, Deno.env.get('STRIPE_WEBHOOK_SECRET')!)

  switch (event.type) {
    case 'customer.subscription.updated':
    case 'customer.subscription.deleted': {
      const sub = event.data.object as Stripe.Subscription
      await supabase.from('subscriptions')
        .update({
          status: sub.status,
          seat_count: sub.items.data[0]?.quantity ?? 1,
          current_period_end: new Date(sub.current_period_end * 1000).toISOString(),
          updated_at: new Date().toISOString(),
        })
        .eq('stripe_subscription_id', sub.id)
      break
    }
    case 'invoice.payment_failed': {
      const inv = event.data.object as Stripe.Invoice
      // Trigger notification to trainer
      await supabase.from('notifications').insert({
        user_id: await getTrainerByCustomer(inv.customer as string),
        type: 'payment_failed',
        payload: { invoice_id: inv.id, amount: inv.amount_due },
      })
      break
    }
  }

  return new Response('ok', { status: 200 })
})
```

### add-client-seat

Called when a trainer confirms adding a new client.

```typescript
// supabase/functions/add-client-seat/index.ts
Deno.serve(async (req) => {
  const { trainer_id, client_id } = await req.json()
  // 1. Create TrainerClientAssignment
  // 2. Increment Stripe subscription item quantity by 1
  // 3. Return updated monthly cost
})
```

### send-push-notification

Dispatches to Expo Push service.

```typescript
// supabase/functions/send-push-notification/index.ts
Deno.serve(async (req) => {
  const { user_id, title, body, data } = await req.json()
  // Fetch user's expo_push_token from users table
  // POST to https://exp.host/--/api/v2/push/send
})
```

---

## Environment variables

```bash
# .env.example — copy to .env and fill in values

# Supabase (from supabase.com project settings or local CLI)
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=your-anon-key
SUPABASE_SERVICE_ROLE_KEY=your-service-role-key  # never expose to client

# Stripe
STRIPE_SECRET_KEY=sk_test_...
STRIPE_PUBLISHABLE_KEY=pk_test_...
STRIPE_WEBHOOK_SECRET=whsec_...
STRIPE_BASE_PRICE_ID=price_...         # $9.99/month base plan price ID
STRIPE_SEAT_PRICE_ID=price_...         # $1.99/month per-seat price ID

# Expo Push
EXPO_ACCESS_TOKEN=your-expo-token

# Encryption key for pgcrypto sensitive fields
ENCRYPTION_KEY=your-32-byte-key
```

---

## VSCode workspace config

### .vscode/extensions.json

```json
{
  "recommendations": [
    "svelte.svelte-vscode",
    "dbaeumer.vscode-eslint",
    "esbenp.prettier-vscode",
    "bradlc.vscode-tailwindcss",
    "ms-vscode.vscode-typescript-next",
    "supabase.supabase",
    "mtxr.sqltools",
    "mtxr.sqltools-driver-pg",
    "expo.vscode-expo-tools",
    "mikestead.dotenv",
    "usernamehw.errorlens",
    "streetsidesoftware.code-spell-checker"
  ]
}
```

### .vscode/settings.json

```json
{
  "editor.formatOnSave": true,
  "editor.defaultFormatter": "esbenp.prettier-vscode",
  "[svelte]": {
    "editor.defaultFormatter": "svelte.svelte-vscode"
  },
  "[sql]": {
    "editor.defaultFormatter": "mtxr.sqltools"
  },
  "typescript.tsdk": "node_modules/typescript/lib",
  "files.exclude": {
    "**/.DS_Store": true,
    "**/node_modules": true,
    "**/.expo": false
  },
  "search.exclude": {
    "**/node_modules": true,
    "**/.expo": true
  },
  "sqltools.connections": [
    {
      "name": "MRAS.AI Local (Supabase)",
      "driver": "PostgreSQL",
      "server": "localhost",
      "port": 54322,
      "database": "postgres",
      "username": "postgres",
      "password": "postgres"
    }
  ]
}
```

### .cursorrules

```
# MRAS.AI — Cursor AI rules

## Project context
Three-panel fitness coaching platform: Superadmin (web), Trainer (web), Client (iOS).
Trainer-led billing: $9.99/month base + $1.99/month per additional client.
Clients join and use the app free.

## Stack
- Mobile: Expo (React Native) — iOS primary
- Web: SvelteKit — trainer + admin panels
- Backend: Supabase (PostgreSQL + Auth + Realtime + Storage + Edge Functions)
- Payments: Stripe metered billing
- Notifications: Expo Push → APNs

## Security rules (non-negotiable)
- NEVER expose SUPABASE_SERVICE_ROLE_KEY to any client code (mobile or web)
- NEVER generate public URLs for progress photos — always use signed URLs
- NEVER write data access logic that bypasses RLS — all DB access goes through the Supabase client with the anon key, which respects RLS policies
- ALWAYS use parameterised queries — never string-interpolate user input into SQL
- ALWAYS encrypt injury/health condition text fields using pgcrypto before storing

## Code conventions
- TypeScript strict mode throughout (no `any`)
- Supabase types generated from schema: `supabase gen types typescript`
- Mobile: Expo Router for navigation, NativeWind for styling
- Web: SvelteKit with Svelte stores for auth state
- Edge functions: Deno TypeScript

## File naming
- Mobile screens: kebab-case (today-view.tsx, workout-execution.tsx)
- Web routes: SvelteKit file-based (+page.svelte, +layout.svelte, +page.server.ts)
- Edge functions: one function per directory (stripe-webhook/index.ts)

## Database rules
- All queries scoped through RLS — never use service role key in client code
- Trainer can only access clients in trainer_client_assignments with status='active'
- Progress photos accessed via storage.from('progress-photos').createSignedUrl() only
- Sensitive fields (injuries) encrypted with pgcrypto symmetric encryption

## Do not build (deferred to post-MVP)
- AI workout suggestions
- Full nutrition logging / food database
- Community features / leaderboards
- Wearable integrations
- In-app video calls
- Trainer marketplace
```

---

## Local development setup

### Prerequisites

```bash
# Install Supabase CLI
brew install supabase/tap/supabase   # macOS
# or
npm install -g supabase

# Install Node.js 20+, pnpm
npm install -g pnpm

# Install Expo CLI
npm install -g expo-cli

# Install EAS CLI (for iOS builds)
npm install -g eas-cli
```

### Bootstrap

```bash
# Clone and install
git clone https://github.com/your-org/mras-ai
cd mras-ai
pnpm install

# Start local Supabase (PostgreSQL + Auth + Storage + Realtime)
supabase start

# Apply migrations
supabase db reset   # runs all migrations + seed

# Generate TypeScript types from schema
supabase gen types typescript --local > apps/mobile/types/database.ts
supabase gen types typescript --local > apps/web/src/lib/types/database.ts

# Start web panel
cd apps/web && pnpm dev

# Start mobile app (iOS simulator)
cd apps/mobile && expo start --ios
```

### Supabase local endpoints

```
API URL:      http://localhost:54321
DB URL:       postgresql://postgres:postgres@localhost:54322/postgres
Studio UI:    http://localhost:54323
Inbucket:     http://localhost:54324  (email testing)
Storage:      http://localhost:54321/storage/v1
```

---

## Stripe setup (trainer billing)

### Products to create in Stripe dashboard

1. Product: "MRAS.AI Trainer Plan"
   - Price 1: $9.99/month flat recurring → set as `STRIPE_BASE_PRICE_ID`
   - Price 2: $1.99/month per seat (licensed) → set as `STRIPE_SEAT_PRICE_ID`

### Subscription creation flow (trainer signup)

```typescript
// When trainer completes signup after 14-day trial
const subscription = await stripe.subscriptions.create({
  customer: trainer.stripe_customer_id,
  items: [
    { price: process.env.STRIPE_BASE_PRICE_ID, quantity: 1 },
    { price: process.env.STRIPE_SEAT_PRICE_ID, quantity: 1 }, // starts at 1 (base client)
  ],
  trial_end: Math.floor(Date.now() / 1000) + 14 * 86400,
  payment_behavior: 'default_incomplete',
})
```

### Add client seat

```typescript
// When trainer confirms adding a new client
const subscription = await stripe.subscriptions.retrieve(trainer.stripe_subscription_id)
const seatItem = subscription.items.data.find(i => i.price.id === SEAT_PRICE_ID)

await stripe.subscriptionItems.update(seatItem.id, {
  quantity: seatItem.quantity + 1,
  proration_behavior: 'always_invoice',
})
```

---

## Supabase Storage bucket config

```sql
-- In Supabase dashboard or via CLI
insert into storage.buckets (id, name, public) values
  ('progress-photos', 'progress-photos', false),  -- PRIVATE — signed URLs only
  ('exercise-videos', 'exercise-videos', true),    -- public CDN for exercise demos
  ('message-media',  'message-media',  false);     -- PRIVATE — signed URLs only
```

```typescript
// Generating a signed URL for a progress photo (expires in 60 seconds)
const { data } = await supabase.storage
  .from('progress-photos')
  .createSignedUrl(photo.storage_path, 60)

// Never use getPublicUrl() for private buckets
```

---

## Build notes

### iOS (Expo EAS Build)

```bash
# Configure EAS
eas build:configure

# Development build (for simulator)
eas build --platform ios --profile development

# Production build (App Store)
eas build --platform ios --profile production

# Submit to App Store
eas submit --platform ios
```

### Web (SvelteKit)

```bash
cd apps/web
pnpm build       # builds static/SSR output
pnpm preview     # preview production build
```

### Deploy targets

| Service | Platform | Notes |
|---|---|---|
| Web panels | Vercel / Cloudflare Pages | SvelteKit adapter-auto |
| Supabase | Supabase Cloud | Managed PostgreSQL + all services |
| Edge functions | Supabase Edge | Deploy via `supabase functions deploy` |
| iOS app | App Store | Via EAS Build + EAS Submit |

---

*Architecture document — MRAS.AI. Built with Expo, SvelteKit, Supabase, and Stripe.*
