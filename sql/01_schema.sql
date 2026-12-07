-- =====================================================================
--  مدیریت چک
--  01 — ساختار جدول، ایندکس‌ها، تریگر و ویو خلاصه
--
--  این فایل را یک بار در Supabase → SQL Editor اجرا کنید.
--  اجرای دوباره‌ی آن خطا نمی‌دهد (همه دستورات IF NOT EXISTS هستند).
-- =====================================================================

-- برای gen_random_uuid()
create extension if not exists pgcrypto;

-- ---------------------------------------------------------------------
-- جدول اصلی چک‌ها
-- ---------------------------------------------------------------------
create table if not exists public.checks (
    id               uuid         primary key default gen_random_uuid(),

    -- صاحب رکورد؛ به صورت خودکار از کاربر لاگین‌شده پر می‌شود
    owner_id         uuid         not null default auth.uid()
                                  references auth.users (id) on delete cascade,

    check_number     text         not null default '',
    amount           bigint       not null default 0 check (amount >= 0),
    due_date_jalali  varchar(10)  not null
                                  check (due_date_jalali ~ '^[0-9]{4}/[0-9]{2}/[0-9]{2}$'),
    reason           text         not null default '',
    description      text         not null default '',
    status           text         not null default 'pending'
                                  check (status in ('pending', 'passed', 'returned')),

    created_at       timestamptz  not null default now(),
    updated_at       timestamptz  not null default now()
);

comment on table  public.checks                 is 'مدیریت چک';
comment on column public.checks.amount          is 'مبلغ به ریال (عدد صحیح، بدون اعشار)';
comment on column public.checks.due_date_jalali is 'تاریخ سررسید شمسی به شکل YYYY/MM/DD';
comment on column public.checks.status          is 'pending = در انتظار / passed = پاس شده / returned = برگشت شده';
comment on column public.checks.owner_id        is 'کاربر مالک رکورد (auth.users)';

-- ---------------------------------------------------------------------
-- ایندکس‌ها (بر اساس owner_id چون همه کوئری‌ها با RLS فیلتر می‌شوند)
-- ---------------------------------------------------------------------
create index if not exists checks_owner_due_date_idx on public.checks (owner_id, due_date_jalali);
create index if not exists checks_owner_status_idx   on public.checks (owner_id, status);
create index if not exists checks_owner_number_idx   on public.checks (owner_id, check_number);
create index if not exists checks_owner_created_idx  on public.checks (owner_id, created_at desc);

-- ---------------------------------------------------------------------
-- به‌روزرسانی خودکار updated_at
-- ---------------------------------------------------------------------
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
    new.updated_at = now();
    return new;
end;
$$;

drop trigger if exists checks_set_updated_at on public.checks;
create trigger checks_set_updated_at
    before update on public.checks
    for each row
    execute function public.set_updated_at();

-- ---------------------------------------------------------------------
-- ویو خلاصه (اختیاری، برای گزارش‌گیری)
-- security_invoker = true یعنی قوانین RLS جدول هم روی این ویو اعمال می‌شود
-- ---------------------------------------------------------------------
create or replace view public.checks_summary
with (security_invoker = true) as
select
    owner_id,
    count(*)                                                  as total_count,
    coalesce(sum(amount), 0)                                  as total_amount,
    count(*) filter (where status = 'pending')                as pending_count,
    coalesce(sum(amount) filter (where status = 'pending'), 0) as pending_amount,
    count(*) filter (where status = 'passed')                 as passed_count,
    coalesce(sum(amount) filter (where status = 'passed'), 0)  as passed_amount,
    count(*) filter (where status = 'returned')               as returned_count,
    coalesce(sum(amount) filter (where status = 'returned'), 0) as returned_amount
from public.checks
group by owner_id;
