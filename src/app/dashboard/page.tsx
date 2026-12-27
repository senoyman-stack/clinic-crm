import { Suspense } from "react";
import Image from "next/image";
import { redirect } from "next/navigation";
import { createClient } from "@/lib/supabase/server";
import { signOut } from "../actions/auth";

export const metadata = { title: "דשבורד | אביגיל – תרפיה באומנות" };

// דשבורד – בינתיים דף פתיחה. הכרטיסים (פגישות, תשלומים, משימות) ייבנו בהמשך.
export default function DashboardPage() {
  return (
    <div className="flex flex-1 flex-col">
      <header className="flex items-center justify-between border-b border-line bg-white px-6 py-3">
        <div className="flex items-center gap-3">
          <Image src="/logo.png" alt="" width={28} height={35} />
          <span className="font-extrabold">אביגיל – תרפיה באומנות</span>
        </div>
        <form action={signOut}>
          <button type="submit" className="min-h-11 rounded-xl px-4 text-sm font-semibold text-brand hover:bg-canvas">
            יציאה
          </button>
        </form>
      </header>

      <main className="mx-auto w-full max-w-5xl flex-1 p-6">
        <Suspense fallback={<p className="text-muted">טוען…</p>}>
          <Greeting />
        </Suspense>
      </main>
    </div>
  );
}

async function Greeting() {
  const supabase = await createClient();
  const { data } = await supabase.auth.getUser();
  if (!data.user) redirect("/");

  return (
    <section className="rounded-2xl bg-white p-6 shadow-sm ring-1 ring-line">
      <h1 className="text-2xl font-extrabold">שלום אביגיל</h1>
      <p className="mt-2 text-muted">
        נכנסת למערכת בתור <span dir="ltr">{data.user.email}</span>. כאן יופיעו בקרוב הפגישות של היום, התשלומים והמשימות.
      </p>
    </section>
  );
}
