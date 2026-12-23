-- =====================================================================
--  Sahayi – voice messages and documents in chat
--  Run AFTER schema.sql, payments.sql and worker_options.sql:
--  Supabase Dashboard → SQL Editor → New query → paste → Run.
--  Safe to re-run. (Run it again if you ever re-run schema.sql.)
-- =====================================================================

-- 1. Message columns. `body` stays filled ("🎤 0:12", "📄 quote.pdf") so the
--    inbox preview and older app versions keep working.
alter table public.messages
  add column if not exists message_type text not null default 'text'
    check (message_type in ('text', 'voice', 'document')),
  add column if not exists file_path   text,
  add column if not exists file_name   text check (char_length(file_name) <= 120),
  add column if not exists file_size   bigint check (file_size between 0 and 16777216),
  add column if not exists duration_ms int check (duration_ms between 0 and 600000);

-- A file message may only point inside its own conversation/sender folder.
alter table public.messages drop constraint if exists messages_file_check;
alter table public.messages add constraint messages_file_check check (
  (message_type = 'text' and file_path is null)
  or (
    message_type <> 'text'
    and file_path is not null
    and file_name is not null
    and starts_with(file_path, conversation_id::text || '/' || sender_id::text || '/')
  )
);

grant insert (message_type, file_path, file_name, file_size, duration_ms)
  on public.messages to authenticated;

-- 2. PRIVATE bucket, 16 MB per file.
--    Path convention: <conversation-id>/<sender-id>/<filename>
insert into storage.buckets (id, name, public, file_size_limit)
values ('chat-files', 'chat-files', false, 16777216)
on conflict (id) do update
  set public = excluded.public,
      file_size_limit = excluded.file_size_limit;

drop policy if exists "chat files: members can read" on storage.objects;
create policy "chat files: members can read"
  on storage.objects for select to authenticated
  using (
    case when bucket_id = 'chat-files'
      then public.is_conversation_member(((storage.foldername(name))[1])::uuid)
      else false
    end
  );

drop policy if exists "chat files: members can upload" on storage.objects;
create policy "chat files: members can upload"
  on storage.objects for insert to authenticated
  with check (
    case when bucket_id = 'chat-files'
      then (storage.foldername(name))[2] = (select auth.uid())::text
        and public.conversation_accepts_messages(((storage.foldername(name))[1])::uuid)
      else false
    end
  );

drop policy if exists "chat files: delete own uploads" on storage.objects;
create policy "chat files: delete own uploads"
  on storage.objects for delete to authenticated
  using (
    bucket_id = 'chat-files'
    and (storage.foldername(name))[2] = (select auth.uid())::text
  );
