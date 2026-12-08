import {
  fetchBaseQuery,
  type BaseQueryFn,
  type FetchArgs,
  type FetchBaseQueryError,
} from "@reduxjs/toolkit/query/react";

const SUPABASE_URL = import.meta.env.VITE_SUPABASE_URL as string;
const SUPABASE_ANON_KEY = import.meta.env.VITE_SUPABASE_ANON_KEY as string;

/**
 * Base query for Supabase Auth's REST API (sign-in, refresh, user, logout).
 * Sign-in happens in Supabase; the Taskora API only verifies the token.
 */
export const supabaseAuthQuery: BaseQueryFn<
  string | FetchArgs,
  unknown,
  FetchBaseQueryError
> = fetchBaseQuery({
  baseUrl: `${SUPABASE_URL}/auth/v1`,
  prepareHeaders: (headers) => {
    headers.set("apikey", SUPABASE_ANON_KEY);
    return headers;
  },
});

/** Browser URL that starts "Continue with Google" via Supabase OAuth. */
export function googleSignInUrl(callbackUrl: string) {
  const params = new URLSearchParams({
    provider: "google",
    redirect_to: callbackUrl,
    prompt: "select_account",
  });
  return `${SUPABASE_URL}/auth/v1/authorize?${params}`;
}
