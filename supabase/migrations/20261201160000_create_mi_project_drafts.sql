-- MI-RETRIEVE-CODE: cloud draft storage
-- Run this migration in the Supabase SQL Editor for the linked project.
create table if not exists public.mi_project_drafts (
  user_id uuid primary key references auth.users(id) on delete cascade,
  draft jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.mi_project_drafts enable row level security;

grant select, insert, update, delete on table public.mi_project_drafts to authenticated;

do $$
begin
  if not exists (
    select 1 from pg_policies
    where schemaname = 'public'
      and tablename = 'mi_project_drafts'
      and policyname = 'Users can read their own project drafts'
  ) then
    create policy "Users can read their own project drafts"
      on public.mi_project_drafts for select
      to authenticated
      using (auth.uid() = user_id);
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'public'
      and tablename = 'mi_project_drafts'
      and policyname = 'Users can insert their own project drafts'
  ) then
    create policy "Users can insert their own project drafts"
      on public.mi_project_drafts for insert
      to authenticated
      with check (auth.uid() = user_id);
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'public'
      and tablename = 'mi_project_drafts'
      and policyname = 'Users can update their own project drafts'
  ) then
    create policy "Users can update their own project drafts"
      on public.mi_project_drafts for update
      to authenticated
      using (auth.uid() = user_id)
      with check (auth.uid() = user_id);
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'public'
      and tablename = 'mi_project_drafts'
      and policyname = 'Users can delete their own project drafts'
  ) then
    create policy "Users can delete their own project drafts"
      on public.mi_project_drafts for delete
      to authenticated
      using (auth.uid() = user_id);
  end if;
end
$$;

-- Refresh PostgREST's schema cache so the new table is immediately discoverable.
notify pgrst, 'reload schema';
