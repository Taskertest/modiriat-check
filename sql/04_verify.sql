-- =====================================================================
--  04 — بررسی سالم بودن نصب
--  این فایل را در SQL Editor اجرا کنید؛ نباید خطایی بدهد.
-- =====================================================================

-- ۱) جدول ساخته شده؟
select
    column_name,
    data_type,
    is_nullable,
    column_default
from information_schema.columns
where table_schema = 'public' and table_name = 'checks'
order by ordinal_position;

-- ۲) RLS فعال است؟
select relname, relrowsecurity, relforcerowsecurity
from pg_class
where oid = 'public.checks'::regclass;

-- ۳) سیاست‌ها
select policyname, cmd, roles::text, qual, with_check
from pg_policies
where schemaname = 'public' and tablename = 'checks';

-- ۴) ایندکس‌ها
select indexname, indexdef
from pg_indexes
where schemaname = 'public' and tablename = 'checks';

-- ۵) تعداد رکوردها و جمع مبالغ
select
    count(*)                                              as total_count,
    coalesce(sum(amount), 0)                              as total_amount,
    count(*) filter (where status = 'pending')            as pending_count,
    coalesce(sum(amount) filter (where status = 'pending'), 0) as pending_amount
from public.checks;
