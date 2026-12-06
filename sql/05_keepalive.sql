-- =====================================================================
--  05 - بیدار نگه‌داشتن پروژه‌ی رایگان Supabase (Keep-alive)
--
--  چرا؟
--    پروژه‌های پلن Free اگر در یک هفته «فعالیت کافی» نداشته باشند
--    خودکار Pause می‌شوند. مستندات Supabase می‌گوید «چند درخواست
--    کاربر به دیتابیس در هر روز» برای جلوگیری از Pause کافی است.
--
--  چه می‌کند؟
--    ۱) جدول کوچک public.keepalive را با یک ردیف ثابت می‌سازد؛
--       این جدول با کلید عمومی (anon) فقط قابل خواندن است و هیچ
--       داده‌ی حساسی ندارد.
--    ۲) هر ۶ ساعت یک درخواست HTTP واقعی به API خود پروژه می‌زند
--       (PostgREST → SELECT روی keepalive). هم درخواست API ثبت
--       می‌شود، هم یک کوئری واقعی روی دیتابیس اجرا می‌شود.
--    ۳) روزی یک‌بار هم مستقیم روی جدول checks کوئری می‌زند.
--
--  پیش‌نیازها: افزونه‌های pg_cron و pg_net (هر دو در پلن Free موجودند)
--
--  نتیجه: بدون هیچ سرویس بیرونی و بدون نیاز به روشن بودن کامپیوتر،
--         پروژه بیدار می‌ماند. اگر روزی خواستی بررسی کنی:
--
--           select jobid, jobname, schedule, active from cron.job;
--           select jobid, status, return_message, start_time
--             from cron.job_run_details order by runid desc limit 10;
--           select id, status_code, left(content, 60)
--             from net._http_response order by id desc limit 5;
-- =====================================================================

create extension if not exists pg_cron;
create extension if not exists pg_net;

-- ---------------------------------------------------------------------
-- جدول ضربان (فقط خواندنی برای کلید عمومی)
-- ---------------------------------------------------------------------
create table if not exists public.keepalive (
    id         integer primary key,
    note       text,
    updated_at timestamptz not null default now()
);

insert into public.keepalive (id, note)
values (1, 'heartbeat row for keep-alive pings')
on conflict (id) do nothing;

alter table public.keepalive enable row level security;

grant select on public.keepalive to anon, authenticated;

drop policy if exists "keepalive_read_all" on public.keepalive;
create policy "keepalive_read_all"
    on public.keepalive
    for select
    to anon, authenticated
    using (true);

-- ---------------------------------------------------------------------
-- کرون شماره ۱: درخواست HTTP واقعی به API پروژه، هر ۶ ساعت
-- (کلید anon عمومی است و در config.js هم همین کلید هست)
-- ---------------------------------------------------------------------
select cron.schedule(
    'keepalive-http',
    '17 */6 * * *',
    $job$
    select net.http_get(
        url := 'https://aftesxcdwplvgxoeqhcz.supabase.co/rest/v1/keepalive?select=*&limit=1',
        headers := jsonb_build_object(
            'apikey', 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImFmdGVzeGNkd3Bsdmd4b2VxaGN6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTY1MjE2MTYsImV4cCI6MjExMjA5NzYxNn0.3iRO9Oqhq8InLysY4fFJouDmcb5Hx9OcBJjymVKPhOQ',
            'Authorization', 'Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImFmdGVzeGNkd3Bsdmd4b2VxaGN6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTY1MjE2MTYsImV4cCI6MjExMjA5NzYxNn0.3iRO9Oqhq8InLysY4fFJouDmcb5Hx9OcBJjymVKPhOQ'
        ),
        timeout_milliseconds := 15000
    );
    $job$
);

-- ---------------------------------------------------------------------
-- کرون شماره ۲: کوئری مستقیم روی جدول اصلی، روزی یک‌بار
-- ---------------------------------------------------------------------
select cron.schedule(
    'keepalive-checks',
    '42 2 * * *',
    $job$ select count(*) from public.checks $job$
);
