import Image from "next/image";
import { LoginForm } from "./login-form";

// דף הכניסה. מי שכבר מחובר מועבר אוטומטית לדשבורד (ב-proxy).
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
        <LoginForm />
      </div>
    </main>
  );
}
