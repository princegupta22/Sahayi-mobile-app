-- =====================================================================
--  Sahayi – "Delete chat" from the Messages tab
--  Run AFTER schema.sql:
--  Supabase Dashboard → SQL Editor → New query → paste → Run.
--  Safe to re-run. (Run it again if you ever re-run schema.sql.)
--
--  Deleting a chat only hides it from the person who deleted it. The other
--  person keeps their copy. A newer message brings the chat back, showing
--  only what was sent after the delete.
-- =====================================================================

create table if not exists public.chat_clears (
  conversation_id  uuid not null references public.conversations (id) on delete cascade,
  user_id          uuid not null references public.profiles (id) on delete cascade,
  cleared_at       timestamptz not null default now(),
  primary key (conversation_id, user_id)
);

alter table public.chat_clears enable row level security;

drop policy if exists "chat clears: read own" on public.chat_clears;
create policy "chat clears: read own"
  on public.chat_clears for select to authenticated
  using (user_id = (select auth.uid()));

-- Written only through delete_chat().
revoke insert, update, delete on public.chat_clears from authenticated, anon;
grant select on public.chat_clears to authenticated;

create or replace function public.delete_chat(cid uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not public.is_conversation_member(cid) then
    raise exception 'not a member of this conversation';
  end if;

  insert into public.chat_clears (conversation_id, user_id)
  values (cid, (select auth.uid()))
  on conflict (conversation_id, user_id) do update set cleared_at = now();
end;
$$;

revoke execute on function public.delete_chat(uuid) from public, anon;
grant  execute on function public.delete_chat(uuid) to authenticated;

-- Cleared messages are no longer readable by the person who cleared them.
-- This also covers the chat screen, unread counts and realtime.
drop policy if exists "messages: members can read" on public.messages;
create policy "messages: members can read"
  on public.messages for select to authenticated
  using (
    public.is_conversation_member(conversation_id)
    and created_at > coalesce(
      (select k.cleared_at
         from public.chat_clears k
        where k.conversation_id = messages.conversation_id
          and k.user_id = (select auth.uid())),
      '-infinity'::timestamptz)
  );

-- Inbox without chats that have nothing new since they were deleted.
create or replace function public.my_conversations()
returns table (
  id               uuid,
  other_user_id    uuid,
  other_name       text,
  other_avatar_url text,
  last_message     text,
  last_message_at  timestamptz,
  unread_count     bigint
)
language sql
stable
security invoker
set search_path = ''
as $$
  select
    c.id,
    p.id,
    p.name,
    p.avatar_url,
    c.last_message,
    c.last_message_at,
    (select count(*)
       from public.messages m
      where m.conversation_id = c.id
        and m.sender_id <> (select auth.uid())
        and m.read_at is null)
  from public.conversations c
  join public.profiles p
    on p.id = case when c.user_a = (select auth.uid()) then c.user_b else c.user_a end
  left join public.chat_clears k
    on k.conversation_id = c.id and k.user_id = (select auth.uid())
  where (select auth.uid()) in (c.user_a, c.user_b)
    and c.last_message is not null
    and c.last_message_at > coalesce(k.cleared_at, '-infinity'::timestamptz)
  order by c.last_message_at desc;
$$;

revoke execute on function public.my_conversations() from public, anon;
grant  execute on function public.my_conversations() to authenticated;
