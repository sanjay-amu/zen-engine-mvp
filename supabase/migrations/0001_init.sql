create extension if not exists pgcrypto;

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text,
  timezone text default 'UTC',
  stress_baseline smallint check (stress_baseline between 1 and 10),
  energy_baseline smallint check (energy_baseline between 1 and 10),
  primary_goal text,
  onboarding_summary jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.check_ins (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  source text not null check (source in ('text', 'voice', 'slider')),
  raw_input text,
  mood_score smallint check (mood_score between 1 and 10),
  stress_score smallint check (stress_score between 1 and 10),
  energy_score smallint check (energy_score between 1 and 10),
  body_flags text[] not null default '{}',
  ai_tags text[] not null default '{}',
  created_at timestamptz not null default now()
);

create table public.session_plans (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  check_in_id uuid references public.check_ins(id) on delete set null,
  title text not null,
  session_type text not null check (session_type in ('mobility', 'breath', 'mindfulness', 'mixed')),
  duration_minutes smallint not null check (duration_minutes between 1 and 30),
  plan jsonb not null,
  plan_version integer not null default 1,
  created_at timestamptz not null default now()
);

create table public.sessions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  session_plan_id uuid references public.session_plans(id) on delete set null,
  started_at timestamptz not null default now(),
  completed_at timestamptz,
  completion_ratio numeric(5,2) not null default 0,
  avg_pose_score numeric(5,2),
  avg_breath_score numeric(5,2),
  session_feedback smallint check (session_feedback between 1 and 5),
  metadata jsonb not null default '{}'::jsonb
);

create table public.ai_insights (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  insight_type text not null check (insight_type in ('daily', 'weekly', 'encouragement', 'risk_flag')),
  insight_date date not null,
  payload jsonb not null,
  created_at timestamptz not null default now(),
  unique (user_id, insight_type, insight_date)
);

create table public.subscriptions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null unique references public.profiles(id) on delete cascade,
  provider text not null default 'stripe',
  provider_customer_id text,
  provider_subscription_id text,
  status text not null check (status in ('trialing', 'active', 'past_due', 'canceled', 'paused')),
  current_period_end timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index check_ins_user_created_idx on public.check_ins(user_id, created_at desc);
create index session_plans_user_created_idx on public.session_plans(user_id, created_at desc);
create index sessions_user_started_idx on public.sessions(user_id, started_at desc);
create index ai_insights_user_date_idx on public.ai_insights(user_id, insight_date desc);

alter table public.profiles enable row level security;
alter table public.check_ins enable row level security;
alter table public.session_plans enable row level security;
alter table public.sessions enable row level security;
alter table public.ai_insights enable row level security;
alter table public.subscriptions enable row level security;

create policy "profiles_select_own"
on public.profiles for select
to authenticated
using ((select auth.uid()) = id);

create policy "profiles_insert_own"
on public.profiles for insert
to authenticated
with check ((select auth.uid()) = id);

create policy "profiles_update_own"
on public.profiles for update
to authenticated
using ((select auth.uid()) = id)
with check ((select auth.uid()) = id);

create policy "check_ins_manage_own"
on public.check_ins for all
to authenticated
using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);

create policy "session_plans_manage_own"
on public.session_plans for all
to authenticated
using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);

create policy "sessions_manage_own"
on public.sessions for all
to authenticated
using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);

create policy "ai_insights_select_own"
on public.ai_insights for select
to authenticated
using ((select auth.uid()) = user_id);

create policy "subscriptions_select_own"
on public.subscriptions for select
to authenticated
using ((select auth.uid()) = user_id);
