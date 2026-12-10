import type { T_supabase_session } from "@/types/auth";
import {
  createApi,
  fetchBaseQuery,
  type BaseQueryFn,
  type FetchArgs,
  type FetchBaseQueryError,
} from "@reduxjs/toolkit/query/react";
import { removeAuthInfo, setSession } from "./features/auth.slice";
import { supabaseAuthQuery } from "./supabaseAuthQuery";

type AuthState = { auth: { accessToken: string; refreshToken: string } };

const rawBaseQuery = fetchBaseQuery({
  baseUrl: import.meta.env.VITE_API_BASE_URL as string,
  credentials: "include",
  prepareHeaders: (headers, { getState }) => {
    const { accessToken } = (getState() as AuthState).auth;
    if (accessToken && !headers.has("Authorization")) {
      headers.set("Authorization", `Bearer ${accessToken}`);
    }
    return headers;
  },
});

/** Shared so parallel 401s trigger a single refresh. */
let refreshing: Promise<boolean> | null = null;

const customBaseQuery: BaseQueryFn<
  string | FetchArgs,
  unknown,
  FetchBaseQueryError
> = async (args, api, extraOptions) => {
  let result = await rawBaseQuery(args, api, extraOptions);
  if (result.error?.status !== 401) return result;

  const { refreshToken } = (api.getState() as AuthState).auth;
  if (!refreshToken) return result;

  // Access token expired: get a new one from Supabase, then retry once.
  refreshing ??= (async () => {
    const refreshed = await supabaseAuthQuery(
      {
        url: "/token?grant_type=refresh_token",
        method: "POST",
        body: { refresh_token: refreshToken },
      },
      api,
      extraOptions,
    );
    if (refreshed.data) {
      api.dispatch(setSession(refreshed.data as T_supabase_session));
      return true;
    }
    api.dispatch(removeAuthInfo());
    return false;
  })().finally(() => {
    refreshing = null;
  });

  if (await refreshing) {
    result = await rawBaseQuery(args, api, extraOptions);
  }
  return result;
};

export const baseApi = createApi({
  reducerPath: "baseApi",
  baseQuery: customBaseQuery,
  tagTypes: [
    "CATEGORY",
    "JOB",
    "REVIEW",
    "BLOG",
    "REFERRAL_PROGRAM",
    "SUPPORT_TICKET",
    "ME",
    "PROVIDER_FEED",
    "BID",
    "BOOKING",
    "MY_SERVICE",
    "MY_REQUEST",
    "CHAT",
    "NOTIFICATION",
    "PAYMENT",
    "WALLET",
    "REFERRAL",
    "FAVORITE",
    "CARD",
    "ADMIN_DASHBOARD",
    "AUDIT_LOG",
    "ADMIN_USER",
    "VERIFICATION",
    "CERTIFICATION",
    "ADMIN_PAYMENT",
    "CATEGORY_SKILL",
    "ADMIN_REPORT",
    "ADMIN_REFERRAL",
  ],
  endpoints: () => ({}),
});
