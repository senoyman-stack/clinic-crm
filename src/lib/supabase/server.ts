import { createServerClient } from "@supabase/ssr";
import { cookies } from "next/headers";

// חיבור ל-Supabase מצד השרת. משתמש רק במפתח הציבורי;
// ההגנה על הנתונים נעשית בהרשאות (RLS) במסד הנתונים.
export async function createClient() {
  const cookieStore = await cookies();

  return createServerClient(
    process.env.NEXT_PUBLIC_SUPABASE_URL!.trim(),
    process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY!.trim(),
    {
      cookies: {
        getAll() {
          return cookieStore.getAll();
        },
        setAll(cookiesToSet) {
          try {
            cookiesToSet.forEach(({ name, value, options }) =>
              cookieStore.set(name, value, options),
            );
          } catch {
            // נקרא מתוך רכיב שרת שלא יכול לשנות עוגיות; ה-proxy מרענן את החיבור.
          }
        },
      },
    },
  );
}
