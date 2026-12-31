-- =====================================================================
-- מבנה מסד הנתונים – מערכת CRM לקליניקה לתרפיה באומנות
-- מריצים פעם אחת ב-Supabase: SQL Editor ← New query ← הדבקה ← Run.
-- =====================================================================

-- ---------- מטופלים ----------
create table if not exists public.patients (
  id               uuid primary key default gen_random_uuid(),
  full_name        text not null check (length(trim(full_name)) > 1),
  birth_date       date,
  gender           text check (gender in ('female', 'male')),       -- לפנייה מותאמת מגדר בהודעות
  phone            text,
  email            text,
  address          text,
  status           text not null default 'waiting'
                   check (status in ('waiting', 'active', 'ended')), -- ממתין / פעיל / הסתיים
  referral_reason  text,                                             -- סיבת הפנייה
  background       text,                                             -- רקע אישי, משפחתי, רפואי והתפתחותי
  treatment_goals  text,                                             -- מטרות ותוכנית טיפול
  created_at       timestamptz not null default now(),
  updated_at       timestamptz not null default now()
);

-- ---------- אנשי קשר של מטופל (הורים, גורם מפנה, בית ספר...) ----------
create table if not exists public.contacts (
  id          uuid primary key default gen_random_uuid(),
  patient_id  uuid not null references public.patients(id) on delete cascade,
  role        text not null check (role in ('parent', 'referrer', 'school', 'professional', 'family', 'other')),
  full_name   text not null,
  phone       text,
  email       text,
  notes       text,
  created_at  timestamptz not null default now()
);

-- ---------- מחירון לפי סוג טיפול (נערך במסך ההגדרות) ----------
create table if not exists public.service_prices (
  type   text primary key
         check (type in ('individual', 'group', 'dyadic', 'parent_guidance', 'assessment', 'online', 'intro')),
  price  numeric(10, 2) not null default 0 check (price >= 0)
);

-- ---------- פגישות ----------
create table if not exists public.appointments (
  id                uuid primary key default gen_random_uuid(),
  patient_id        uuid not null references public.patients(id) on delete cascade,
  starts_at         timestamptz not null,
  duration_min      integer not null default 45 check (duration_min between 10 and 240),
  type              text not null
                    check (type in ('individual', 'group', 'dyadic', 'parent_guidance', 'assessment', 'online', 'intro')),
  status            text not null default 'scheduled' check (status in ('scheduled', 'completed')),
  price             numeric(10, 2) check (price >= 0),
  summary           text,                                            -- סיכום פגישה
  reminder_sent_at  timestamptz,                                     -- מתי נשלחה תזכורת 24 שעות לפני
  created_at        timestamptz not null default now()
);

-- ---------- תשלומים (בלי פרטי אשראי – אלה נשמרים רק אצל ספק הסליקה) ----------
create table if not exists public.payments (
  id              uuid primary key default gen_random_uuid(),
  patient_id      uuid not null references public.patients(id) on delete cascade,
  appointment_id  uuid references public.appointments(id) on delete set null,
  amount          numeric(10, 2) not null check (amount > 0),
  method          text not null check (method in ('transfer', 'bit', 'cash', 'credit', 'check')),
  paid_at         date not null default current_date,
  invoice_number  text,
  notes           text,
  created_at      timestamptz not null default now()
);

-- ---------- משימות ותזכורות לדשבורד ----------
create table if not exists public.tasks (
  id          uuid primary key default gen_random_uuid(),
  patient_id  uuid references public.patients(id) on delete cascade,
  title       text not null,
  details     text,
  priority    text not null default 'medium' check (priority in ('high', 'medium', 'low')),
  due_date    date,
  done        boolean not null default false,
  source      text not null default 'manual' check (source in ('manual', 'intake', 'system')),
  created_at  timestamptz not null default now()
);

-- ---------- שאלוני קליטה מקוונים + תוצאת המיון של ה-AI ----------
create table if not exists public.intake_submissions (
  id                 uuid primary key default gen_random_uuid(),
  patient_id         uuid not null references public.patients(id) on delete cascade,
  answers            jsonb not null,
  ai_urgency         text check (ai_urgency in ('high', 'medium', 'low')),
  ai_suggested_type  text,
  ai_summary         text,
  ai_processed_at    timestamptz,
  created_at         timestamptz not null default now()
);

-- ---------- ימים חסומים ביומן (חופשות וחגים) ----------
create table if not exists public.blocked_days (
  day     date primary key,
  reason  text
);

-- ---------- אינדקסים לחיפוש מהיר ----------
create index if not exists appointments_starts_at_idx on public.appointments (starts_at);
create index if not exists appointments_patient_idx   on public.appointments (patient_id);
create index if not exists payments_patient_idx       on public.payments (patient_id);
create index if not exists contacts_patient_idx       on public.contacts (patient_id);
create index if not exists tasks_open_idx             on public.tasks (done, priority);

-- ---------- עדכון אוטומטי של "עודכן לאחרונה" ----------
create or replace function public.set_updated_at() returns trigger
language plpgsql set search_path = '' as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

drop trigger if exists patients_updated_at on public.patients;
create trigger patients_updated_at before update on public.patients
  for each row execute function public.set_updated_at();

-- =====================================================================
-- הרשאות (RLS): רק משתמש מחובר רואה ועורך נתונים. מבקר אנונימי לא רואה כלום.
-- הקליניקה היא של מטפלת אחת, ולכן כל משתמש מחובר הוא המטפלת.
-- =====================================================================
do $$
declare t text;
begin
  foreach t in array array['patients', 'contacts', 'service_prices', 'appointments',
                           'payments', 'tasks', 'intake_submissions', 'blocked_days']
  loop
    execute format('alter table public.%I enable row level security', t);
    execute format('drop policy if exists "staff full access" on public.%I', t);
    execute format(
      'create policy "staff full access" on public.%I for all to authenticated using (true) with check (true)', t);
  end loop;
end $$;

-- =====================================================================
-- שאלון הקליטה המקוון: הפונקציה היחידה שמבקר אנונימי רשאי להפעיל.
-- היא רק מוסיפה פנייה חדשה (מטופל בסטטוס "ממתין", איש קשר, תשובות ומשימה),
-- ולא מאפשרת לקרוא שום מידע קיים.
-- =====================================================================
create or replace function public.submit_intake(payload jsonb) returns uuid
language plpgsql security definer set search_path = '' as $$
declare
  v_patient_id uuid;
  v_name   text := trim(coalesce(payload->>'full_name', ''));
  v_parent text := trim(coalesce(payload->>'parent_name', ''));
  v_email  text := trim(coalesce(payload->>'email', ''));
  v_phone  text := trim(coalesce(payload->>'phone', ''));
begin
  if length(v_name) < 2 or length(v_name) > 100 then
    raise exception 'invalid_name';
  end if;
  if v_phone = '' and v_email = '' then
    raise exception 'missing_contact';
  end if;
  if length(payload::text) > 20000 then
    raise exception 'payload_too_large';
  end if;

  insert into public.patients (full_name, birth_date, gender, phone, email, status, referral_reason)
  values (
    v_name,
    nullif(payload->>'birth_date', '')::date,
    nullif(payload->>'gender', ''),
    nullif(v_phone, ''),
    nullif(v_email, ''),
    'waiting',
    left(nullif(trim(payload->>'referral_reason'), ''), 2000)
  )
  returning id into v_patient_id;

  if v_parent <> '' then
    insert into public.contacts (patient_id, role, full_name, phone, email)
    values (v_patient_id, 'parent', left(v_parent, 100), nullif(v_phone, ''), nullif(v_email, ''));
  end if;

  insert into public.intake_submissions (patient_id, answers) values (v_patient_id, payload);

  insert into public.tasks (patient_id, title, priority, due_date, source)
  values (v_patient_id, 'פנייה חדשה משאלון הקליטה: ' || v_name, 'medium', current_date + 2, 'intake');

  return v_patient_id;
end;
$$;

revoke all on function public.submit_intake(jsonb) from public;
grant execute on function public.submit_intake(jsonb) to anon, authenticated;
