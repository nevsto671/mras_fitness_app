create table client_invitations (
  id uuid primary key default gen_random_uuid(),
  trainer_id uuid not null references users(id) on delete cascade,
  client_name text not null,
  client_email text not null,
  token_hash text not null unique,
  status text not null default 'pending'
    check (status in ('pending', 'accepted', 'expired', 'revoked')),
  expires_at timestamptz not null default (now() + interval '7 days'),
  accepted_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Prevent duplicate pending invites from the same trainer to the same email
create unique index client_invitations_pending_unique
  on client_invitations(trainer_id, client_email)
  where status = 'pending';

create index on client_invitations(trainer_id, status);

alter table client_invitations enable row level security;

create policy "invitations_trainer_select" on client_invitations for select using (
  trainer_id = auth.uid()
  or current_user_role() = 'superadmin'
);

create policy "invitations_trainer_insert" on client_invitations for insert with check (
  trainer_id = auth.uid()
  and current_user_role() = 'trainer'
);

create policy "invitations_trainer_update" on client_invitations for update using (
  trainer_id = auth.uid()
);
