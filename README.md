# מערכת CRM לקליניקה לתרפיה באומנות

מערכת לניהול קליניקה פרטית לתרפיה באומנות, שבה עובדת מטפלת אחת. המערכת מרכזת במקום אחד את ניהול המטופלים, היומן, התשלומים והתקשורת.

פרויקט גמר בקורס אוטומציה עסקית. המערכת נבנתה עם Claude Code.

## הכתובת החיה

https://clinic-crm-gray-three.vercel.app

## משתמש דמו

| | |
|---|---|
| מייל | `demo@example.com` |
| סיסמה | `Demo-Clinic-2027` |

> כל הנתונים במערכת הם נתוני דמו פיקטיביים, ואין בה מידע של מטופלים אמיתיים.

## התהליך המרכזי

1. הורה או מטופל ממלאים **שאלון קליטה** מקוון.
2. במערכת נוצר מטופל חדש בסטטוס "ממתין".
3. **AI** קורא את השאלון ומחזיר JSON מובנה: דחיפות, סוג טיפול מומלץ וסיכום.
4. לפי התשובה של ה-AI נוצרת משימה בדשבורד, בעדיפות המתאימה.
5. נשלחים **מיילים אוטומטיים**: אישור להורה והתראה למטפלת.
6. **תהליך מתוזמן** שולח תזכורת 24 שעות לפני כל פגישה.

## טכנולוגיות

| רכיב | כלי |
|---|---|
| ממשק ושרת | Next.js (App Router), TypeScript, Tailwind CSS |
| מסד נתונים והתחברות | Supabase (שרתים באירופה) |
| אחסון | Vercel |

## אבטחה

- מפתחות וסיסמאות נשמרים רק במשתני סביבה. כל קובצי `.env` חסומים ב-`.gitignore`.
- הקובץ [`.env.example`](.env.example) מראה אילו משתנים נדרשים, בלי ערכים.
- לפני כל commit רצה בדיקה אוטומטית (secretlint), שחוסמת קוד שנכנסו אליו מפתחות.

## הרצה מקומית

```bash
npm install
cp .env.example .env.local   # ולמלא ערכים
npm run dev
```

אחרי ההרצה המערכת זמינה בכתובת http://localhost:3000.

---

## English summary

A CRM for a solo art-therapy clinic: patients, calendar, payments, and an online intake form. Submitted intake forms are triaged by AI (structured JSON output), which creates prioritized tasks and triggers automatic emails. A daily scheduled job sends appointment reminders. Built with Next.js, Supabase and Vercel as a final project in a business-automation course. All data in the live demo is fictional.
