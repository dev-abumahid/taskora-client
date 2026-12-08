import type { FetchBaseQueryError } from "@reduxjs/toolkit/query";
import type { SerializedError } from "@reduxjs/toolkit";

/** The API's message from an RTK Query error, or `fallback`. */
export function getApiErrorMessage(
  error: FetchBaseQueryError | SerializedError | undefined,
  fallback: string,
): string {
  if (!error) return fallback;
  if ("data" in error) {
    // Taskora API uses `message`; Supabase Auth uses `msg` / `error_description`.
    const data = error.data as Record<string, unknown> | undefined;
    for (const key of ["message", "msg", "error_description"]) {
      const value = data?.[key];
      if (typeof value === "string" && value) return value;
    }
  }
  if ("message" in error && error.message) return error.message;
  return fallback;
}
