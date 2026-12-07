-- =====================================================================
--  مدیریت چک
--  06 — افزودن وضعیت سوم «برگشت شده» (returned)
--
--  این فایل را یک بار در Supabase → SQL Editor اجرا کنید.
--  اجرای دوباره‌ی آن خطا نمی‌دهد.
-- =====================================================================

-- ---------------------------------------------------------------------
-- ۱) جایگزینی قید وضعیت
--    (نام قید پیش‌فرض checks_status_check است، ولی برای اطمینان هر
--     قید CHECK مربوط به ستون status حذف و دوباره ساخته می‌شود.)
-- ---------------------------------------------------------------------
do $$
declare
    c record;
begin
    for c in
        select conname
        from pg_constraint
        where conrelid = 'public.checks'::regclass
          and contype = 'c'
          and pg_get_constraintdef(oid) ilike '%status%'
    loop
        execute format('alter table public.checks drop constraint %I', c.conname);
    end loop;
end $$;

alter table public.checks
    add constraint checks_status_check
    check (status in ('pending', 'passed', 'returned'));

comment on column public.checks.status
    is 'pending = در انتظار / passed = پاس شده / returned = برگشت شده';

-- ---------------------------------------------------------------------
-- ۲) به‌روزرسانی ویو خلاصه با آمار وضعیت‌های جدید
-- ---------------------------------------------------------------------
create or replace view public.checks_summary
with (security_invoker = true) as
select
    owner_id,
    count(*)                                                   as total_count,
    coalesce(sum(amount), 0)                                   as total_amount,
    count(*) filter (where status = 'pending')                 as pending_count,
    coalesce(sum(amount) filter (where status = 'pending'), 0) as pending_amount,
    count(*) filter (where status = 'passed')                  as passed_count,
    coalesce(sum(amount) filter (where status = 'passed'), 0)  as passed_amount,
    count(*) filter (where status = 'returned')                as returned_count,
    coalesce(sum(amount) filter (where status = 'returned'), 0) as returned_amount
from public.checks
group by owner_id;

-- ---------------------------------------------------------------------
-- ۳) بررسی نهایی
-- ---------------------------------------------------------------------
-- باید فقط یک قید با مقدارهای pending / passed / returned باشد:
--   select conname, pg_get_constraintdef(oid)
--   from pg_constraint
--   where conrelid = 'public.checks'::regclass and contype = 'c';
