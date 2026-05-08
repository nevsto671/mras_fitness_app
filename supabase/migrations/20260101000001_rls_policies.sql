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

-- USERS
create policy "users_select" on users for select using (
  id = auth.uid()
  or current_user_role() = 'superadmin'
  or (current_user_role() = 'trainer' and trainer_has_client(auth.uid(), id))
);

create policy "users_update_own" on users for update using (id = auth.uid());

-- TRAINER PROFILES
create policy "trainer_profiles_select" on trainer_profiles for select using (
  user_id = auth.uid()
  or current_user_role() = 'superadmin'
);

create policy "trainer_profiles_update" on trainer_profiles for update using (user_id = auth.uid());

-- CLIENT PROFILES
create policy "client_profiles_select" on client_profiles for select using (
  user_id = auth.uid()
  or current_user_role() = 'superadmin'
  or (current_user_role() = 'trainer' and trainer_has_client(auth.uid(), user_id))
);

create policy "client_profiles_update" on client_profiles for update using (user_id = auth.uid());

-- TRAINER-CLIENT ASSIGNMENTS
create policy "assignments_select" on trainer_client_assignments for select using (
  trainer_id = auth.uid()
  or client_id = auth.uid()
  or current_user_role() = 'superadmin'
);

-- WORKOUT PLANS
create policy "workout_plans_select" on workout_plans for select using (
  client_id = auth.uid()
  or trainer_id = auth.uid()
  or current_user_role() = 'superadmin'
);

create policy "workout_plans_insert" on workout_plans for insert with check (
  trainer_id = auth.uid()
  and trainer_has_client(auth.uid(), client_id)
);

create policy "workout_plans_update" on workout_plans for update using (trainer_id = auth.uid());

-- WORKOUTS
create policy "workouts_select" on workouts for select using (
  exists (
    select 1 from workout_plans wp
    where wp.id = plan_id
    and (wp.client_id = auth.uid() or wp.trainer_id = auth.uid())
  )
  or current_user_role() = 'superadmin'
);

-- WORKOUT EXERCISES
create policy "workout_exercises_select" on workout_exercises for select using (
  exists (
    select 1 from workouts w
    join workout_plans wp on wp.id = w.plan_id
    where w.id = workout_id
    and (wp.client_id = auth.uid() or wp.trainer_id = auth.uid())
  )
  or current_user_role() = 'superadmin'
);

-- WORKOUT LOGS
create policy "workout_logs_select" on workout_logs for select using (
  client_id = auth.uid()
  or (current_user_role() = 'trainer' and trainer_has_client(auth.uid(), client_id))
  or current_user_role() = 'superadmin'
);

create policy "workout_logs_insert" on workout_logs for insert with check (client_id = auth.uid());

-- CHECK-INS
create policy "check_ins_select" on check_ins for select using (
  client_id = auth.uid()
  or trainer_id = auth.uid()
  or current_user_role() = 'superadmin'
);

create policy "check_ins_insert" on check_ins for insert with check (client_id = auth.uid());

create policy "check_ins_trainer_reply" on check_ins for update using (
  trainer_id = auth.uid()
  and trainer_has_client(auth.uid(), client_id)
);

-- PROGRESS PHOTOS
create policy "progress_photos_select" on progress_photos for select using (
  client_id = auth.uid()
  or (current_user_role() = 'trainer' and trainer_has_client(auth.uid(), client_id))
  or current_user_role() = 'superadmin'
);

create policy "progress_photos_insert" on progress_photos for insert with check (client_id = auth.uid());

-- MEASUREMENTS
create policy "measurements_select" on measurements for select using (
  client_id = auth.uid()
  or (current_user_role() = 'trainer' and trainer_has_client(auth.uid(), client_id))
  or current_user_role() = 'superadmin'
);

create policy "measurements_insert" on measurements for insert with check (client_id = auth.uid());

-- MESSAGES
create policy "messages_select" on messages for select using (
  sender_id = auth.uid() or receiver_id = auth.uid()
);

create policy "messages_insert" on messages for insert with check (sender_id = auth.uid());

-- SUBSCRIPTIONS
create policy "subscriptions_select" on subscriptions for select using (
  trainer_id = auth.uid()
  or current_user_role() = 'superadmin'
);

-- NOTIFICATIONS
create policy "notifications_select" on notifications for select using (user_id = auth.uid());

create policy "notifications_update" on notifications for update using (user_id = auth.uid());

-- AUDIT LOGS
create policy "audit_logs_select" on audit_logs for select using (
  current_user_role() = 'superadmin'
);
