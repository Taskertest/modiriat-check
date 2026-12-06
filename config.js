/* =====================================================================
   تنظیمات اتصال به دیتابیس
   ---------------------------------------------------------------------
   فقط این دو مقدار را از پنل Supabase پر کن:

   Supabase Dashboard → Project Settings → API

       SUPABASE_URL      =  Project URL        (مثل https://abcd1234.supabase.co)
       SUPABASE_ANON_KEY =  anon public key    (کلید بلندي که با eyJ شروع می‌شود)

   ⚠️ کلید anon برای استفاده در مرورگر ساخته شده و «عمومی» است؛
      امنیت واقعی با سیاست‌های RLS در فایل sql/02_rls_policies.sql تأمین می‌شود.

   ⛔ هرگز کلید service_role را اینجا نگذار.
   ===================================================================== */

window.APP_CONFIG = {
    SUPABASE_URL: "https://aftesxcdwplvgxoeqhcz.supabase.co",
    SUPABASE_ANON_KEY: "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImFmdGVzeGNkd3Bsdmd4b2VxaGN6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTY1MjE2MTYsImV4cCI6MjExMjA5NzYxNn0.3iRO9Oqhq8InLysY4fFJouDmcb5Hx9OcBJjymVKPhOQ"
};
