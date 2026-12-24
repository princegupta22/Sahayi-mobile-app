-- =====================================================================
--  Sahayi – block / unblock a contact from chat
--  Run AFTER schema.sql, payments.sql, worker_options.sql and chat_media.sql:
--  Supabase Dashboard → SQL Editor → New query → paste → Run.
--  Safe to re-run. (Run it again if you ever re-run worker_options.sql.)
--
--  While either person has blocked the other, neither can send messages,
--  voice notes or files, and neither gets the other's phone number.
--  Old messages stay readable. Both people can see that the block exists.
-- =====================================================================

-- Unblocking sets active = false instead of deleting the row, because
-- realtime delete events are not filtered by RLS.
create table if not exists public.user_blocks (
  blocker_id  uuid not null references public.profiles (id) on delete cascade,
  blocked_id  uuid not null references public.profiles (id) on delete cascade,
  active      boolean not null default true,
  updated_at  timestamptz not null default now(),
  primary key (blocker_id, blocked_id),
  check (blocker_id <> blocked_id)
);

create index if not exists user_blocks_blocked_idx on public.user_blocks (blocked_id);

alter table public.user_blocks enable row level security;

drop policy if exists "user blocks: read own" on public.user_blocks;
create policy "user blocks: read own"
  on public.user_blocks for select to authenticated
  using ((select auth.uid()) in (blocker_id, blocked_id));

-- Written only through set_block().
revoke insert, update, delete on public.user_blocks from authenticated, anon;
grant select on public.user_blocks to authenticated;

create or replace function public.set_block(other_user uuid, block boolean)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  me uuid := (select auth.uid());
begin
  if me is null then
    raise exception 'not authenticated';
  end if;
  if other_user is null or other_user = me then
    raise exception 'invalid user';
  end if;

  insert into public.user_blocks (blocker_id, blocked_id, active)
  values (me, other_user, block)
  on conflict (blocker_id, blocked_id)
    do update set active = excluded.active, updated_at = now();
end;
$$;

revoke execute on function public.set_block(uuid, boolean) from public, anon;
grant  execute on function public.set_block(uuid, boolean) to authenticated;

-- Only used inside the security definer functions below.
create or replace function public.is_blocked_pair(a uuid, b uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.user_blocks k
     where k.active
       and ((k.blocker_id = a and k.blocked_id = b)
         or (k.blocker_id = b and k.blocked_id = a))
  );
$$;

revoke execute on function public.is_blocked_pair(uuid, uuid)
  from public, anon, authenticated;

-- The message insert and file upload policies already call this.
create or replace function public.conversation_accepts_messages(cid uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
      from public.conversations c
     where c.id = cid
       and (select auth.uid()) in (c.user_a, c.user_b)
       and not public.is_blocked_pair(c.user_a, c.user_b)
       and public.user_accepts_messages(
             case when c.user_a = (select auth.uid()) then c.user_b else c.user_a end
           )
  );
$$;

create or replace function public.worker_phone(wid uuid)
returns text
language sql
stable
security definer
set search_path = ''
as $$
  select w.phone
    from public.workers w
   where w.id = wid
     and (
       w.user_id = (select auth.uid())
       or (
         public.is_paid()
         and w.phone_public
         and not public.is_blocked_pair(w.user_id, (select auth.uid()))
       )
     );
$$;

-- Lets the other person's open chat update at once.
do $$
begin
  alter publication supabase_realtime add table public.user_blocks;
exception when duplicate_object then null;
end $$;
