import type {
  T_forgot_password_request,
  T_login_request,
  T_verify_otp_request,
  T_profile_update_request,
  T_referral_validation,
  T_signup_request,
  T_signup_response,
  T_supabase_session,
  T_supabase_user,
  T_user_sync_request,
} from "@/types/auth";
import type { ApiResponse } from "@/types/global.types";
import { baseApi } from "../baseApi";
import { supabaseAuthQuery } from "../supabaseAuthQuery";
import type { FetchBaseQueryError } from "@reduxjs/toolkit/query";

const authApi = baseApi.injectEndpoints({
  endpoints: (builder) => ({
    /** Email + password sign-in (Supabase Auth). */
    login: builder.mutation<T_supabase_session, T_login_request>({
      queryFn: async (body, api, extraOptions) => {
        const result = await supabaseAuthQuery(
          { url: "/token?grant_type=password", method: "POST", body },
          api,
          extraOptions,
        );
        return result.error
          ? { error: result.error }
          : { data: result.data as T_supabase_session };
      },
    }),

    /** Creates a Supabase account; role and names go in user metadata. */
    signup: builder.mutation<T_signup_response, T_signup_request>({
      queryFn: async ({ redirectTo, ...body }, api, extraOptions) => {
        const result = await supabaseAuthQuery(
          {
            url: `/signup?${new URLSearchParams({ redirect_to: redirectTo })}`,
            method: "POST",
            body,
          },
          api,
          extraOptions,
        );
        return result.error
          ? { error: result.error }
          : { data: result.data as T_signup_response };
      },
    }),

    /** Saves metadata (e.g. the role of a new Google user) on the Supabase user. */
    updateSupabaseUser: builder.mutation<
      T_supabase_user,
      { accessToken: string; data: Record<string, string> }
    >({
      queryFn: async ({ accessToken, data }, api, extraOptions) => {
        const result = await supabaseAuthQuery(
          {
            url: "/user",
            method: "PUT",
            headers: { Authorization: `Bearer ${accessToken}` },
            body: { data },
          },
          api,
          extraOptions,
        );
        return result.error
          ? { error: result.error }
          : { data: result.data as T_supabase_user };
      },
    }),

    /** Emails a password reset link (Supabase `resetPasswordForEmail`). */
    forgotPassword: builder.mutation<null, T_forgot_password_request>({
      queryFn: async ({ email, redirectTo }, api, extraOptions) => {
        const result = await supabaseAuthQuery(
          {
            url: `/recover?${new URLSearchParams({ redirect_to: redirectTo })}`,
            method: "POST",
            body: { email },
          },
          api,
          extraOptions,
        );
        return result.error ? { error: result.error } : { data: null };
      },
    }),

    /** Exchanges an email link's `token_hash` for a session (`verifyOTP`). */
    verifyOtp: builder.mutation<T_supabase_session, T_verify_otp_request>({
      queryFn: async (body, api, extraOptions) => {
        const result = await supabaseAuthQuery(
          { url: "/verify", method: "POST", body },
          api,
          extraOptions,
        );
        return result.error
          ? { error: result.error }
          : { data: result.data as T_supabase_session };
      },
    }),

    /** Sets a new password for the signed-in (recovery) session. */
    updatePassword: builder.mutation<
      T_supabase_user,
      { accessToken: string; password: string }
    >({
      queryFn: async ({ accessToken, password }, api, extraOptions) => {
        const result = await supabaseAuthQuery(
          {
            url: "/user",
            method: "PUT",
            headers: { Authorization: `Bearer ${accessToken}` },
            body: { password },
          },
          api,
          extraOptions,
        );
        return result.error
          ? { error: result.error }
          : { data: result.data as T_supabase_user };
      },
    }),

    /** New access token, e.g. so it carries metadata that was just updated. */
    refreshSession: builder.mutation<T_supabase_session, string>({
      queryFn: async (refreshToken, api, extraOptions) => {
        const result = await supabaseAuthQuery(
          {
            url: "/token?grant_type=refresh_token",
            method: "POST",
            body: { refresh_token: refreshToken },
          },
          api,
          extraOptions,
        );
        return result.error
          ? { error: result.error }
          : { data: result.data as T_supabase_session };
      },
    }),

    /** The signed-in user, for a token received from the Google callback. */
    getSupabaseUser: builder.mutation<T_supabase_user, string>({
      queryFn: async (accessToken, api, extraOptions) => {
        const result = await supabaseAuthQuery(
          {
            url: "/user",
            headers: { Authorization: `Bearer ${accessToken}` },
          },
          api,
          extraOptions,
        );
        return result.error
          ? { error: result.error }
          : { data: result.data as T_supabase_user };
      },
    }),

    /** Ends the Supabase session (revokes the refresh token). */
    logout: builder.mutation<null, string>({
      queryFn: async (accessToken, api, extraOptions) => {
        const result = await supabaseAuthQuery(
          {
            url: "/logout",
            method: "POST",
            headers: { Authorization: `Bearer ${accessToken}` },
          },
          api,
          extraOptions,
        );
        return result.error
          ? { error: result.error as FetchBaseQueryError }
          : { data: null };
      },
    }),

    /** Taskora user record for the signed-in account (404 if not synced yet). */
    getMe: builder.query<ApiResponse<unknown>, void>({
      query: () => ({ url: "/users/me", method: "GET" }),
      providesTags: ["ME"],
    }),

    /** Creates the Taskora user record after a first sign-in. */
    syncUser: builder.mutation<ApiResponse<unknown>, T_user_sync_request>({
      query: (body) => ({ url: "/users/sync", method: "POST", body }),
      invalidatesTags: ["ME"],
    }),

    validateReferralCode: builder.query<
      ApiResponse<T_referral_validation>,
      string
    >({
      query: (code) => ({
        url: `/referrals/validate/${encodeURIComponent(code)}`,
        method: "GET",
      }),
    }),

    /** Saves first/last name (and Google photo) on the Taskora profile. */
    updateProfile: builder.mutation<
      ApiResponse<unknown>,
      T_profile_update_request
    >({
      query: (body) => ({ url: "/me/profile", method: "POST", body }),
      invalidatesTags: ["ME"],
    }),
  }),
});

export const {
  useSignupMutation,
  useForgotPasswordMutation,
  useVerifyOtpMutation,
  useUpdatePasswordMutation,
  useUpdateSupabaseUserMutation,
  useRefreshSessionMutation,
  useLazyValidateReferralCodeQuery,
  useUpdateProfileMutation,
  useLoginMutation,
  useGetSupabaseUserMutation,
  useLogoutMutation,
  useGetMeQuery,
  useLazyGetMeQuery,
  useSyncUserMutation,
} = authApi;
