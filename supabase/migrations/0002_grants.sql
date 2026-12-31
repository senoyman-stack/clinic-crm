-- =====================================================================
-- הרשאות גישה לטבלאות: משתמש מחובר (המטפלת) רשאי לקרוא ולערוך.
-- מבקר אנונימי לא מקבל גישה לשום טבלה – רק לפונקציית שאלון הקליטה.
-- מעבר לזה, כל שורה מוגנת גם בכללי ה-RLS שהוגדרו ב-0001.
-- =====================================================================
grant usage on schema public to anon, authenticated;

grant select, insert, update, delete on
  public.patients, public.contacts, public.service_prices, public.appointments,
  public.payments, public.tasks, public.intake_submissions, public.blocked_days
to authenticated;

revoke all on
  public.patients, public.contacts, public.service_prices, public.appointments,
  public.payments, public.tasks, public.intake_submissions, public.blocked_days
from anon;

grant execute on function public.submit_intake(jsonb) to anon, authenticated;
