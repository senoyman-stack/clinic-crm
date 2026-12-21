import Image from "next/image";

// דף הכניסה – שלב 0: תצוגה בלבד. הכניסה האמיתית (Supabase + אימות דו-שלבי) תחובר בשלב הבא.
export default function LoginPage() {
  return (
    <main className="flex flex-1 items-center justify-center p-6">
      <div className="w-full max-w-sm rounded-2xl bg-white p-8 shadow-sm ring-1 ring-line">
        <div className="mb-8 flex flex-col items-center gap-3 text-center">
          <Image src="/logo.png" alt="הלוגו של הקליניקה" width={56} height={70} priority />
          <div>
            <h1 className="text-2xl font-extrabold">אביגיל – תרפיה באומנות</h1>
            <p className="mt-1 text-sm text-muted">כניסה למערכת הניהול</p>
          </div>
        </div>

        <form className="flex flex-col gap-4">
          <label className="flex flex-col gap-1.5">
            <span className="text-sm font-semibold">דואר אלקטרוני</span>
            <input
              type="email"
              name="email"
              autoComplete="email"
              dir="ltr"
              required
              className="min-h-11 rounded-xl border border-line px-3 text-left outline-none focus:border-brand focus:ring-2 focus:ring-aqua"
            />
          </label>
          <label className="flex flex-col gap-1.5">
            <span className="text-sm font-semibold">סיסמה</span>
            <input
              type="password"
              name="password"
              autoComplete="current-password"
              dir="ltr"
              required
              className="min-h-11 rounded-xl border border-line px-3 text-left outline-none focus:border-brand focus:ring-2 focus:ring-aqua"
            />
          </label>
          <button
            type="submit"
            disabled
            className="mt-2 min-h-11 rounded-xl bg-brand font-bold text-white hover:bg-brand-dark disabled:cursor-not-allowed disabled:opacity-70"
          >
            כניסה
          </button>
          <p className="text-center text-xs text-muted">הכניסה תופעל בקרוב</p>
        </form>
      </div>
    </main>
  );
}
