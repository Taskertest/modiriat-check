/* =====================================================================
   تنظیمات اتصال به دیتابیس
   ---------------------------------------------------------------------
   SUPABASE_URL / SUPABASE_ANON_KEY : از پنل Supabase → Project Settings → API

   LOGIN_EMAIL : ایمیلِ داخلی حساب. کاربر آن را نمی‌بیند و در صفحه‌ی ورود
                 فقط رمز عبور وارد می‌شود. (برای احراز هویت Supabase لازم است.)

   ⚠️ کلید anon «عمومی» است؛ امنیت واقعی با سیاست‌های RLS در sql/02_rls_policies.sql
      تأمین می‌شود.
   ⛔ هرگز کلید service_role را اینجا نگذار.
   ===================================================================== */

window.APP_CONFIG = {
    SUPABASE_URL: "https://aftesxcdwplvgxoeqhcz.supabase.co",
    SUPABASE_ANON_KEY: "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImFmdGVzeGNkd3Bsdmd4b2VxaGN6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTY1MjE2MTYsImV4cCI6MjExMjA5NzYxNn0.3iRO9Oqhq8InLysY4fFJouDmcb5Hx9OcBJjymVKPhOQ",
    LOGIN_EMAIL: "damarisraponicaj36@gmail.com"
};
