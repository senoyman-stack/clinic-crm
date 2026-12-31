-- =====================================================================
-- נתוני דמו – כל השמות, הטלפונים והפרטים כאן בדויים לחלוטין.
-- התאריכים מחושבים ביחס להיום, כך שהדשבורד תמיד נראה עדכני.
-- אפשר להריץ שוב: הנתונים הקודמים של הדמו נמחקים ונוצרים מחדש.
-- =====================================================================

delete from public.patients where id::text like '00000000-0000-4000-8000-%';

insert into public.service_prices (type, price) values
  ('individual', 350), ('group', 200), ('dyadic', 400), ('parent_guidance', 350),
  ('assessment', 900), ('online', 320), ('intro', 0)
on conflict (type) do update set price = excluded.price;

-- ---------- מטופלים ----------
insert into public.patients
  (id, full_name, birth_date, gender, phone, email, address, status, referral_reason, background, treatment_goals, created_at)
values
  ('00000000-0000-4000-8000-000000000001', 'נועה לוי',     current_date - interval '9 years',  'female', '050-0000001', 'parent1@example.com', 'רחוב הדמו 1, עיר לדוגמה', 'active',
   'קשיי ויסות רגשי והתפרצויות כעס בבית ובבית הספר.', 'בת אמצע מתוך שלושה. מעבר דירה לפני שנה.', 'שיפור ביטוי רגשי באמצעות ציור; כלים להרגעה עצמית.', now() - interval '5 months'),
  ('00000000-0000-4000-8000-000000000002', 'איתי כהן',      current_date - interval '7 years',  'male',   '050-0000002', 'parent2@example.com', 'רחוב הדמו 2, עיר לדוגמה', 'active',
   'חרדת פרידה מאז תחילת כיתה א׳.', 'בן יחיד. התפתחות תקינה.', 'הפחתת חרדה, חיזוק תחושת ביטחון.', now() - interval '3 months'),
  ('00000000-0000-4000-8000-000000000003', 'מאיה פרץ',      current_date - interval '15 years', 'female', '050-0000003', 'teen3@example.com',   'רחוב הדמו 3, עיר לדוגמה', 'active',
   'דימוי עצמי נמוך ונסיגה חברתית.', 'תלמידת כיתה י׳.', 'חיזוק הדימוי העצמי דרך יצירה בחומרים.', now() - interval '2 months'),
  ('00000000-0000-4000-8000-000000000004', 'יואב מזרחי',    current_date - interval '11 years', 'male',   '050-0000004', 'parent4@example.com', 'רחוב הדמו 4, עיר לדוגמה', 'active',
   'קשב וריכוז, תסכול מהיר.', 'מאובחן עם הפרעת קשב.', 'שיפור סבילות לתסכול.', now() - interval '6 weeks'),
  ('00000000-0000-4000-8000-000000000005', 'שירה אברהם',    current_date - interval '34 years', 'female', '050-0000005', 'adult5@example.com',  'רחוב הדמו 5, עיר לדוגמה', 'active',
   'עיבוד אובדן.', 'פנתה בעקבות פטירת הורה.', 'מרחב לעיבוד אבל באמצעות יצירה.', now() - interval '4 months'),
  ('00000000-0000-4000-8000-000000000006', 'עומר דוד',      current_date - interval '6 years',  'male',   '050-0000006', 'parent6@example.com', 'רחוב הדמו 6, עיר לדוגמה', 'waiting',
   'הגיע דרך שאלון הקליטה: קשיי הסתגלות בגן.', null, null, now() - interval '1 day'),
  ('00000000-0000-4000-8000-000000000007', 'תמר ביטון',     current_date - interval '13 years', 'female', '050-0000007', 'parent7@example.com', 'רחוב הדמו 7, עיר לדוגמה', 'waiting',
   'הפניה מיועצת בית הספר.', null, null, now() - interval '3 days'),
  ('00000000-0000-4000-8000-000000000008', 'דניאל חדד',     current_date - interval '10 years', 'male',   '050-0000008', 'parent8@example.com', 'רחוב הדמו 8, עיר לדוגמה', 'ended',
   'קשיים חברתיים.', 'סיים תהליך של שנה.', 'הושגו המטרות.', now() - interval '14 months');

-- ---------- אנשי קשר ----------
insert into public.contacts (patient_id, role, full_name, phone, email) values
  ('00000000-0000-4000-8000-000000000001', 'parent',   'רונית לוי',          '050-0000101', 'parent1@example.com'),
  ('00000000-0000-4000-8000-000000000001', 'school',   'יועצת בית הספר (דמו)', '03-0000102', null),
  ('00000000-0000-4000-8000-000000000002', 'parent',   'אבי כהן',            '050-0000201', 'parent2@example.com'),
  ('00000000-0000-4000-8000-000000000004', 'parent',   'מיכל מזרחי',         '050-0000401', 'parent4@example.com'),
  ('00000000-0000-4000-8000-000000000004', 'professional', 'פסיכולוגית מטפלת (דמו)', '050-0000402', null),
  ('00000000-0000-4000-8000-000000000006', 'parent',   'הדס דוד',            '050-0000601', 'parent6@example.com'),
  ('00000000-0000-4000-8000-000000000007', 'referrer', 'יועצת בית הספר (דמו)', '03-0000701', null);

-- ---------- פגישות: עבר (הושלמו) והיום/השבוע (מתוכננות) ----------
-- שעון ישראל: (תאריך + שעה) at time zone 'Asia/Jerusalem'
insert into public.appointments (patient_id, starts_at, type, status, price, summary) values
  -- היום
  ('00000000-0000-4000-8000-000000000001', (current_date + time '09:00') at time zone 'Asia/Jerusalem', 'individual', 'scheduled', 350, null),
  ('00000000-0000-4000-8000-000000000002', (current_date + time '11:00') at time zone 'Asia/Jerusalem', 'individual', 'scheduled', 350, null),
  ('00000000-0000-4000-8000-000000000005', (current_date + time '16:30') at time zone 'Asia/Jerusalem', 'online',     'scheduled', 320, null),
  -- מחר ובימים הקרובים
  ('00000000-0000-4000-8000-000000000003', (current_date + 1 + time '15:00') at time zone 'Asia/Jerusalem', 'individual', 'scheduled', 350, null),
  ('00000000-0000-4000-8000-000000000007', (current_date + 2 + time '10:00') at time zone 'Asia/Jerusalem', 'intro',      'scheduled', 0,   null),
  ('00000000-0000-4000-8000-000000000004', (current_date + 3 + time '14:00') at time zone 'Asia/Jerusalem', 'dyadic',     'scheduled', 400, null),
  -- עבר
  ('00000000-0000-4000-8000-000000000001', (current_date - 7 + time '09:00') at time zone 'Asia/Jerusalem', 'individual', 'completed', 350, 'ציירה את "הבית שלי"; ביטוי רגשי פתוח יותר מבעבר.'),
  ('00000000-0000-4000-8000-000000000002', (current_date - 7 + time '11:00') at time zone 'Asia/Jerusalem', 'individual', 'completed', 350, 'עבודה בפלסטלינה; נפרד מההורה בקלות יחסית.'),
  ('00000000-0000-4000-8000-000000000003', (current_date - 6 + time '15:00') at time zone 'Asia/Jerusalem', 'individual', 'completed', 350, 'קולאז׳ על חוזקות; שיתוף ראשוני.'),
  ('00000000-0000-4000-8000-000000000004', (current_date - 4 + time '14:00') at time zone 'Asia/Jerusalem', 'individual', 'completed', 350, 'משחק בניה; התמודדות עם תסכול כשהמגדל נפל.'),
  ('00000000-0000-4000-8000-000000000005', (current_date - 7 + time '16:30') at time zone 'Asia/Jerusalem', 'online',     'completed', 320, 'יצירת מכתב מצויר להורה שנפטר.'),
  ('00000000-0000-4000-8000-000000000001', (current_date - 14 + time '09:00') at time zone 'Asia/Jerusalem', 'individual', 'completed', 350, 'היכרות עם חומרים חדשים.'),
  ('00000000-0000-4000-8000-000000000004', (current_date - 11 + time '14:00') at time zone 'Asia/Jerusalem', 'parent_guidance', 'completed', 350, 'הדרכת הורים: גבולות ושגרה.');

-- ---------- תשלומים (חלק מהפגישות שהושלמו עדיין לא שולמו = חוב פתוח) ----------
insert into public.payments (patient_id, appointment_id, amount, method, paid_at, invoice_number)
select a.patient_id, a.id, a.price, m.method, (a.starts_at at time zone 'Asia/Jerusalem')::date, 'DEMO-' || row_number() over (order by a.starts_at)
from public.appointments a
join (values
  ('00000000-0000-4000-8000-000000000001'::uuid, 'bit'),
  ('00000000-0000-4000-8000-000000000002'::uuid, 'transfer'),
  ('00000000-0000-4000-8000-000000000005'::uuid, 'credit')
) as m(patient_id, method) on m.patient_id = a.patient_id
where a.status = 'completed';

-- ---------- משימות ----------
insert into public.tasks (patient_id, title, priority, due_date, source) values
  ('00000000-0000-4000-8000-000000000006', 'פנייה חדשה משאלון הקליטה: עומר דוד', 'high',   current_date,     'intake'),
  ('00000000-0000-4000-8000-000000000007', 'לשלוח הסכם טיפול לפני פגישת ההיכרות', 'medium', current_date + 1, 'manual'),
  ('00000000-0000-4000-8000-000000000004', 'חוב פתוח: 2 פגישות שלא שולמו',        'medium', current_date + 3, 'system'),
  ('00000000-0000-4000-8000-000000000003', 'לכתוב סיכום ביניים',                 'low',    current_date + 7, 'manual');

-- ---------- ימים חסומים (דוגמה) ----------
insert into public.blocked_days (day, reason) values (current_date + 10, 'חופשה (דמו)')
on conflict (day) do nothing;
