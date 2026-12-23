-- =====================================================================
--  Sahayi – ONE payment (₹149) right after signup unlocks everything.
--  Run AFTER payments.sql and play_billing.sql:
--  Supabase Dashboard → SQL Editor → New query. Safe to re-run.
-- =====================================================================

-- Anyone who already paid for either unlock gets full access.
update public.profiles
   set is_paid = true,
       paid_at = coalesce(paid_at, worker_paid_at, now()),
       is_worker_paid = true,
       worker_paid_at = coalesce(worker_paid_at, paid_at, now())
 where is_paid or is_worker_paid;

-- Browsing workers now needs the payment too (the app is locked until paid).
drop policy if exists "workers: signed-in users can read" on public.workers;
drop policy if exists "workers: paid users can read" on public.workers;
create policy "workers: paid users can read"
  on public.workers for select to authenticated
  using ((select public.is_paid()) or user_id = (select auth.uid()));
