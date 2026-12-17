
-- 康达专转本智能刷题系统 V4.0
-- 在 Supabase Dashboard -> SQL Editor 中执行
create table if not exists public.user_data (
  user_id uuid primary key references auth.users(id) on delete cascade,
  bank jsonb not null default '[]'::jsonb,
  learning_state jsonb not null default '{"records":[],"wrong":[],"reviews":{},"selected":"英语"}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.user_data enable row level security;

drop policy if exists "Users can read own data" on public.user_data;
create policy "Users can read own data"
on public.user_data for select
to authenticated
using (auth.uid() = user_id);

drop policy if exists "Users can insert own data" on public.user_data;
create policy "Users can insert own data"
on public.user_data for insert
to authenticated
with check (auth.uid() = user_id);

drop policy if exists "Users can update own data" on public.user_data;
create policy "Users can update own data"
on public.user_data for update
to authenticated
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

-- 不授予匿名用户访问权限；只允许已登录用户通过 RLS 访问自己的行。
grant select, insert, update on public.user_data to authenticated;
revoke all on public.user_data from anon;
