-- =====================================================================
--  02 — امنیت (Row Level Security)
--
--  با اجرای این فایل:
--    • کاربر بدون ورود (anon) هیچ دسترسی‌ای به داده‌ها ندارد.
--    • هر کاربر لاگین‌شده فقط رکوردهای خودش را می‌بیند و تغییر می‌دهد.
--
--  بعد از 01_schema.sql اجرا شود.
-- =====================================================================

alter table public.checks enable row level security;

-- هیچ دسترسی پیش‌فرضی برای کاربران ناشناس
revoke all on table public.checks from anon;
revoke all on table public.checks from public;

-- کاربران لاگین‌شده مجوز پایه دارند (فیلتر واقعی با policyها انجام می‌شود)
grant select, insert, update, delete on table public.checks to authenticated;
grant select on table public.checks_summary to authenticated;
revoke all on table public.checks_summary from anon;

-- ---------------------------------------------------------------------
-- سیاست‌ها: هر کاربر فقط رکوردهای خودش
-- ---------------------------------------------------------------------
drop policy if exists "checks_select_own" on public.checks;
create policy "checks_select_own"
    on public.checks
    for select
    to authenticated
    using (owner_id = auth.uid());

drop policy if exists "checks_insert_own" on public.checks;
create policy "checks_insert_own"
    on public.checks
    for insert
    to authenticated
    with check (owner_id = auth.uid());

drop policy if exists "checks_update_own" on public.checks;
create policy "checks_update_own"
    on public.checks
    for update
    to authenticated
    using (owner_id = auth.uid())
    with check (owner_id = auth.uid());

drop policy if exists "checks_delete_own" on public.checks;
create policy "checks_delete_own"
    on public.checks
    for delete
    to authenticated
    using (owner_id = auth.uid());
