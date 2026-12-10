import type {
  T_referral_program,
  T_referral_settings,
  T_referral_settings_update,
  T_admin_fraud_flags_page,
  T_admin_fraud_flags_query,
  T_fraud_flag_review,
  T_admin_reward_detail,
  T_admin_rewards_page,
  T_admin_rewards_query,
  T_reward_action,
  T_wallet_adjustment,
  T_admin_referral,
  T_admin_referrals_page,
  T_admin_referrals_query,
  T_referral_overview,
  T_referral_range,
  T_referral_report_file,
  T_referral_report_query,
  T_referral_revenue_report,
} from "@/types/admin-referral";
import { baseApi } from "../baseApi";
import {
  toReferralSettings,
  toAdminFraudFlagsPage,
  toAdminRewardDetail,
  toAdminRewardsPage,
  toAdminReferralDetail,
  toAdminReferralsPage,
  toReferralOverview,
  toReferralReportFile,
  toReferralRevenueReport,
} from "./admin-referral-normalize";

type Envelope = { data?: unknown };

/** Admin side of the referral programs (/admin/referrals/...). */
const adminReferralApi = baseApi.injectEndpoints({
  endpoints: (builder) => ({
    /** Funnel, rewards by status, redemptions and open fraud work. */
    getReferralOverview: builder.query<T_referral_overview, T_referral_range>({
      query: (params) => ({
        url: "/admin/referrals/overview",
        method: "GET",
        params,
      }),
      transformResponse: (response: Envelope) =>
        toReferralOverview(response.data),
      providesTags: [{ type: "ADMIN_REFERRAL", id: "OVERVIEW" }],
    }),

    /** Program economics: volume, fees, reward cost and net revenue. */
    getReferralRevenueReport: builder.query<
      T_referral_revenue_report,
      T_referral_range
    >({
      query: (params) => ({
        url: "/admin/referrals/revenue-report",
        method: "GET",
        params,
      }),
      transformResponse: (response: Envelope) =>
        toReferralRevenueReport(response.data),
      providesTags: [{ type: "ADMIN_REFERRAL", id: "OVERVIEW" }],
    }),

    /** Generates a CSV of referrals (one or both programs) for a range. */
    exportReferralReport: builder.mutation<
      T_referral_report_file,
      T_referral_report_query
    >({
      query: ({ program, from, to }) => ({
        url: "/admin/referrals/reports",
        method: "GET",
        params: { from, to, format: "csv", ...(program ? { program } : {}) },
      }),
      transformResponse: (response: Envelope) =>
        toReferralReportFile(response.data),
    }),

    /** Referral connections (the ledger), filtered and paged. */
    getAdminReferrals: builder.query<
      T_admin_referrals_page,
      T_admin_referrals_query
    >({
      query: ({ search, ...params }) => ({
        url: "/admin/referrals",
        method: "GET",
        params: {
          ...params,
          ...(search?.trim() ? { search: search.trim() } : {}),
        },
      }),
      transformResponse: (response: Envelope, _meta, { page, limit }) =>
        toAdminReferralsPage(response.data, page, limit),
      providesTags: [{ type: "ADMIN_REFERRAL", id: "LIST" }],
    }),

    getAdminReferral: builder.query<T_admin_referral, string>({
      query: (id) => ({ url: `/admin/referrals/${id}`, method: "GET" }),
      transformResponse: (response: Envelope) =>
        toAdminReferralDetail(response.data),
      providesTags: (_result, _error, id) => [{ type: "ADMIN_REFERRAL", id }],
    }),

    /** Rewards ledger, filtered and paged. */
    getAdminRewards: builder.query<T_admin_rewards_page, T_admin_rewards_query>(
      {
        query: (params) => ({
          url: "/admin/referrals/rewards",
          method: "GET",
          params,
        }),
        transformResponse: (response: Envelope, _meta, { page, limit }) =>
          toAdminRewardsPage(response.data, page, limit),
        providesTags: [{ type: "ADMIN_REFERRAL", id: "REWARDS" }],
      },
    ),

    /** A reward with its qualifying jobs and fraud flags. */
    getAdminReward: builder.query<T_admin_reward_detail, string>({
      query: (id) => ({
        url: `/admin/referrals/rewards/${id}`,
        method: "GET",
      }),
      transformResponse: (response: Envelope) =>
        toAdminRewardDetail(response.data),
      providesTags: (_result, _error, id) => [
        { type: "ADMIN_REFERRAL", id: `REWARD-${id}` },
      ],
    }),

    /** POST /rewards/:id/approve | hold | reject with an audit reason. */
    updateRewardStatus: builder.mutation<
      unknown,
      { id: string; action: T_reward_action; reason: string }
    >({
      query: ({ id, action, reason }) => ({
        url: `/admin/referrals/rewards/${id}/${action}`,
        method: "POST",
        body: { reason },
      }),
      invalidatesTags: (_result, _error, { id }) => [
        { type: "ADMIN_REFERRAL", id: "REWARDS" },
        { type: "ADMIN_REFERRAL", id: `REWARD-${id}` },
        { type: "ADMIN_REFERRAL", id: "OVERVIEW" },
      ],
    }),

    /** Manual credit or debit of a user's reward / cashback wallet. */
    adjustWallet: builder.mutation<unknown, T_wallet_adjustment>({
      query: ({ userId, ...body }) => ({
        url: `/admin/wallets/${userId}/adjustments`,
        method: "POST",
        body,
      }),
      invalidatesTags: [
        { type: "ADMIN_REFERRAL", id: "REWARDS" },
        { type: "ADMIN_REFERRAL", id: "OVERVIEW" },
      ],
    }),

    /** Fraud flags raised by the referral rules, filtered and paged. */
    getFraudFlags: builder.query<
      T_admin_fraud_flags_page,
      T_admin_fraud_flags_query
    >({
      query: (params) => ({
        url: "/admin/referrals/fraud-flags",
        method: "GET",
        params,
      }),
      transformResponse: (response: Envelope, _meta, { page, limit }) =>
        toAdminFraudFlagsPage(response.data, page, limit),
      providesTags: [{ type: "ADMIN_REFERRAL", id: "FRAUD_FLAGS" }],
    }),

    /** Clear or confirm a flag; clearing also releases a held reward. */
    reviewFraudFlag: builder.mutation<unknown, T_fraud_flag_review>({
      query: ({ id, ...body }) => ({
        url: `/admin/referrals/fraud-flags/${id}/review`,
        method: "PATCH",
        body,
      }),
      invalidatesTags: [
        { type: "ADMIN_REFERRAL", id: "FRAUD_FLAGS" },
        { type: "ADMIN_REFERRAL", id: "REWARDS" },
        { type: "ADMIN_REFERRAL", id: "OVERVIEW" },
        { type: "ADMIN_REFERRAL", id: "LIST" },
      ],
    }),

    /** Rules and amounts of the provider or seeker referral program. */
    getReferralSettings: builder.query<T_referral_settings, T_referral_program>(
      {
        query: (program) => ({
          url: `/admin/referrals/settings/${program}`,
          method: "GET",
        }),
        transformResponse: (response: Envelope, _meta, program) =>
          toReferralSettings(response.data, program),
        providesTags: (_result, _error, program) => [
          { type: "ADMIN_REFERRAL", id: `SETTINGS-${program}` },
        ],
      },
    ),

    updateReferralSettings: builder.mutation<
      T_referral_settings,
      { program: T_referral_program; body: T_referral_settings_update }
    >({
      query: ({ program, body }) => ({
        url: `/admin/referrals/settings/${program}`,
        method: "PUT",
        body,
      }),
      transformResponse: (response: Envelope, _meta, { program }) =>
        toReferralSettings(response.data, program),
      // The PUT answers with the saved settings: no refetch needed.
      async onQueryStarted({ program }, { dispatch, queryFulfilled }) {
        try {
          const { data } = await queryFulfilled;
          dispatch(
            adminReferralApi.util.upsertQueryData(
              "getReferralSettings",
              program,
              data,
            ),
          );
        } catch {
          // The form shows the error.
        }
      },
    }),
  }),
});

export const {
  useGetReferralOverviewQuery,
  useGetReferralRevenueReportQuery,
  useExportReferralReportMutation,
  useGetAdminReferralsQuery,
  useGetAdminReferralQuery,
  useGetAdminRewardsQuery,
  useGetAdminRewardQuery,
  useUpdateRewardStatusMutation,
  useAdjustWalletMutation,
  useGetFraudFlagsQuery,
  useReviewFraudFlagMutation,
  useGetReferralSettingsQuery,
  useUpdateReferralSettingsMutation,
} = adminReferralApi;
