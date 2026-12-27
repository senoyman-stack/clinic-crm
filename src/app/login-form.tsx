"use client";

import { useActionState } from "react";
import { signIn, type LoginState } from "./actions/auth";

const inputClass =
  "min-h-11 rounded-xl border border-line px-3 text-left outline-none focus:border-brand focus:ring-2 focus:ring-aqua";

export function LoginForm() {
  const [state, formAction, pending] = useActionState<LoginState, FormData>(signIn, {});

  return (
    <form action={formAction} className="flex flex-col gap-4">
      <label className="flex flex-col gap-1.5">
        <span className="text-sm font-semibold">דואר אלקטרוני</span>
        <input type="email" name="email" autoComplete="email" dir="ltr" required className={inputClass} />
      </label>
      <label className="flex flex-col gap-1.5">
        <span className="text-sm font-semibold">סיסמה</span>
        <input
          type="password"
          name="password"
          autoComplete="current-password"
          dir="ltr"
          required
          className={inputClass}
        />
      </label>

      <p role="alert" aria-live="polite" className="min-h-5 text-center text-sm font-semibold text-red-700">
        {state.error}
      </p>

      <button
        type="submit"
        disabled={pending}
        className="min-h-11 rounded-xl bg-brand font-bold text-white hover:bg-brand-dark disabled:cursor-wait disabled:opacity-70"
      >
        {pending ? "מתחברת…" : "כניסה"}
      </button>
    </form>
  );
}
