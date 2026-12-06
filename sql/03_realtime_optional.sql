-- =====================================================================
--  03 — (اختیاری) همگام‌سازی زنده بین دستگاه‌ها
--
--  اگر این را اجرا کنید، تغییرات روی موبایل بلافاصله در لپ‌تاپ دیده می‌شود.
--  اجرای دوباره خطا نمی‌دهد.
-- =====================================================================

do $$
begin
    if not exists (
        select 1
        from pg_publication_tables
        where pubname    = 'supabase_realtime'
          and schemaname = 'public'
          and tablename  = 'checks'
    ) then
        alter publication supabase_realtime add table public.checks;
    end if;
end $$;
