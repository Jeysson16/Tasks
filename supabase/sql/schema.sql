create table if not exists activities (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  description text,
  category text,
  priority int not null default 2,
  start_at timestamptz not null,
  end_at timestamptz not null,
  status text not null default 'scheduled',
  estimated_minutes int,
  recurrence jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  activity_id uuid references activities(id) on delete set null,
  type text not null,
  title text not null,
  body text not null,
  scheduled_at timestamptz,
  sent_at timestamptz,
  read_at timestamptz,
  source text not null default 'system',
  priority int not null default 2,
  action_required boolean not null default false,
  metadata jsonb,
  created_at timestamptz not null default now()
);

create table if not exists user_settings (
  user_id uuid primary key references auth.users(id) on delete cascade,
  timezone text not null default 'UTC',
  notification_preferences jsonb not null default '{}',
  quiet_hours jsonb,
  ai_aggressiveness int not null default 2,
  device_push_token text,
  updated_at timestamptz not null default now()
);

alter table activities enable row level security;
alter table notifications enable row level security;
alter table user_settings enable row level security;

create policy activities_owner on activities
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

create policy notifications_owner on notifications
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

create policy user_settings_owner on user_settings
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

