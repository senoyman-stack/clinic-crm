"use server";

import { redirect } from "next/navigation";
import { createClient } from "@/lib/supabase/server";

export type LoginState = { error?: string };

export async function signIn(_prev: LoginState, formData: FormData): Promise<LoginState> {
  const email = String(formData.get("email") ?? "").trim();
  const password = String(formData.get("password") ?? "");

  if (!email || !password) {
    return { error: "יש למלא דואר אלקטרוני וסיסמה." };
  }

  let error;
  try {
    const supabase = await createClient();
    ({ error } = await supabase.auth.signInWithPassword({ email, password }));
  } catch (e) {
    console.error("שגיאת כניסה (חריגה):", e);
    return { error: "לא הצלחנו להתחבר כרגע. נסו שוב בעוד רגע. (קוד: config)" };
  }

  if (error) {
    if (error.code === "invalid_credentials") {
      return { error: "הדואר האלקטרוני או הסיסמה שגויים." };
    }
    if (error.status === 429) {
      return { error: "היו יותר מדי ניסיונות כניסה. נסו שוב בעוד כמה דקות." };
    }
    console.error("שגיאת כניסה:", error.status, error.code, error.message);
    // הקוד מוצג כדי לעזור באיתור תקלות; הוא לא חושף מידע רגיש.
    return {
      error: `לא הצלחנו להתחבר כרגע. נסו שוב בעוד רגע. (קוד: ${error.code ?? error.status ?? "לא ידוע"})`,
    };
  }

  redirect("/dashboard");
}

export async function signOut() {
  const supabase = await createClient();
  await supabase.auth.signOut();
  redirect("/");
}
