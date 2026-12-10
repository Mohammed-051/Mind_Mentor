-- MindMentor mood logs table
-- Run this in Supabase SQL editor.

create extension if not exists pgcrypto;

create table if not exists public.mood_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  mood_type text not null,
  note text,
  created_at timestamptz not null default now()
);

alter table public.mood_logs enable row level security;

create policy "Users can read their own mood logs"
  on public.mood_logs
  for select
  using (auth.uid() = user_id);

create policy "Users can insert their own mood logs"
  on public.mood_logs
  for insert
  with check (auth.uid() = user_id);

