import type {
  T_paged,
  T_program_rules,
  T_referral_invite,
  T_referral_progress,
  T_referral_summary,
  T_referred_user,
  T_referred_users_args,
  T_wallet_reward,
  T_wallet_rewards_args,
  T_wallet_summary,
  T_wallet_transaction,
  T_wallet_transactions_args,
  T_wallet_withdrawal,
  T_wallet_withdrawals_args,
  T_withdrawal_request,
} from "@/types/wallet";
import { baseApi } from "../baseApi";

type Json = Record<string, unknown>;

/** Some responses wrap the payload in `data`, some don't. */
const payloadOf = (response: unknown): Json => {
  const body = (response ?? {}) as Json;
  return body.data && typeof body.data === "object" && !Array.isArray(body.data)
    ? (body.data as Json)
    : body;
};
const obj = (value: unknown): Json =>
  value && typeof value === "object" ? (value as Json) : {};
const num = (value: unknown) => Number(value) || 0;
const str = (value: unknown) =>
  typeof value === "string" || typeof value === "number" ? String(value) : "";
const ids = (...values: unknown[]) => values.map(str).filter(Boolean);

/** Drops empty filters, as the Flutter app did ("--" meant "all"). */
const cleanParams = (params: Record<string, string | number | undefined>) =>
  Object.fromEntries(
    Object.entries(params).filter(
      ([, value]) => value !== undefined && value !== "",
    ),
  );

const toRules = (raw: Json): T_program_rules => ({
  registrationReward: num(raw.registrationReward),
  referralReward: num(raw.referralReward),
  minimumTaskAmount: num(raw.minimumTaskAmount),
  currency: str(raw.currency) || "AUD",
});

const toWallet = (raw: Json): T_wallet_summary => {
  const settings = obj(raw.settings);
  const withdrawalEnabled =
    raw.withdrawalEnabled === false || settings.withdrawalEnabled === false
      ? false
      : true;
  const minAmount = num(raw.minimumWithdrawalAmount);

  return {
    availableBalance: num(raw.availableBalance),
    pendingBalance: num(raw.pendingBalance),
    reservedBalance: num(raw.reservedBalance),
    withdrawnTotal: num(raw.withdrawnTotal),
    redeemedTotal: num(raw.redeemedTotal),
    reversedTotal: num(raw.reversedTotal),
    currency: str(raw.currency) || "AUD",
    withdrawalEnabled,
    minimumWithdrawalAmount: minAmount > 0 ? minAmount : 10,
  };
};

const toProgress = (raw: Json): T_referral_progress => ({
  minimum: num(raw.minimum),
  remaining: num(raw.remaining),
  qualified: raw.qualified === true,
});

const toReward = (raw: Json): T_wallet_reward => ({
  id: str(raw.id ?? raw._id),
  rewardType: str(raw.rewardType),
  amount: num(raw.amount),
  currency: str(raw.currency) || "AUD",
  status: str(raw.status),
  statusReason: str(raw.statusReason),
  description: str(raw.description),
  relatedIds: ids(raw.referralId, raw.triggerJobId),
  createdAt: str(raw.createdAt),
});

const toTransaction = (raw: Json): T_wallet_transaction => ({
  id: str(raw.id ?? raw._id),
  transactionType: str(raw.transactionType),
  direction: str(raw.direction),
  balanceBucket: str(raw.balanceBucket),
  amount: num(raw.amount),
  currency: str(raw.currency) || "AUD",
  status: str(raw.status),
  description: str(raw.description),
  relatedIds: ids(raw.referralId, raw.rewardId, raw.jobId),
  createdAt: str(raw.createdAt),
});

const toReferredUser = (raw: Json): T_referred_user => {
  const user = obj(raw.referredUser);
  const rewards = Array.isArray(raw.rewards) ? (raw.rewards as unknown[]) : [];
  const firstReward = rewards.map(obj).find((r) => r.amount != null);
  return {
    id: str(raw.id ?? raw._id),
    status: str(raw.status) || "registered",
    referredRole: str(raw.referredRole),
    registeredAt: str(raw.registeredAt),
    firstName: str(user.firstName).trim(),
    maskedEmail: str(user.maskedEmail).trim(),
    rewardEarned: num(firstReward?.amount),
  };
};

const toWithdrawal = (raw: Json): T_wallet_withdrawal => ({
  id: str(raw.id ?? raw._id),
  createdAt: str(raw.createdAt),
  amount: num(raw.amount),
  currency: str(raw.currency) || "AUD",
  status: str(raw.status) || "pending",
  stripeTransferId: str(raw.stripeTransferId) || undefined,
  failureReason: str(raw.failureReason) || undefined,
});

const toWithdrawalsPage = (
  response: unknown,
  _meta: unknown,
  arg: T_wallet_withdrawals_args,
): T_paged<T_wallet_withdrawal> => {
  const data = payloadOf(response);
  const rawList = Array.isArray(data.items)
    ? (data.items as Json[])
    : Array.isArray(data.data)
      ? (data.data as Json[])
      : [];
  const items = rawList.map(toWithdrawal);
  const total = num(data.total) || items.length;
  const limit = num(data.limit) || arg.limit || 10;
  const totalPages = Math.max(
    1,
    num(data.totalPages) || Math.ceil(total / limit),
  );
  return {
    items,
    total,
    page: num(data.page) || arg.page,
    totalPages,
  };
};

/** `{ items, total, page, totalPages }` with each item mapped. */
const toPage =
  <T>(map: (raw: Json) => T) =>
  (response: unknown, _meta: unknown, arg: { page: number }): T_paged<T> => {
    const data = payloadOf(response);
    const items = Array.isArray(data.items) ? (data.items as Json[]) : [];
    return {
      items: items.map(map),
      total: num(data.total),
      page: num(data.page) || arg.page,
      totalPages: Math.max(1, num(data.totalPages)),
    };
  };

const walletApi = baseApi.injectEndpoints({
  endpoints: (builder) => ({
    /** Referral code, share link, program rules, wallet and progress. */
    getReferralSummary: builder.query<T_referral_summary, void>({
      query: () => ({ url: "/referrals/me", method: "GET" }),
      transformResponse: (response: unknown) => {
        const data = payloadOf(response);
        return {
          shareLink: str(data.shareLink),
          referralCode: str(data.referralCode),
          programRules: toRules(obj(data.programRules)),
          wallet: toWallet(obj(data.wallet)),
          progress: toProgress(obj(data.progress)),
        };
      },
      providesTags: ["REFERRAL"],
    }),

    getReferralProgress: builder.query<T_referral_progress, void>({
      query: () => ({ url: "/referrals/me/progress", method: "GET" }),
      transformResponse: (response: unknown) => toProgress(payloadOf(response)),
      providesTags: ["REFERRAL"],
    }),

    getWalletSummary: builder.query<T_wallet_summary, void>({
      query: () => ({ url: "/wallet/summary", method: "GET" }),
      transformResponse: (response: unknown) => toWallet(payloadOf(response)),
      providesTags: ["WALLET"],
    }),

    /** Rewards of a program (provider unless `program` is given). */
    getWalletRewards: builder.query<
      T_paged<T_wallet_reward>,
      T_wallet_rewards_args
    >({
      query: (args) => ({
        url: "/wallet/rewards",
        method: "GET",
        params: cleanParams({ program: "provider", ...args }),
      }),
      transformResponse: toPage(toReward),
      providesTags: ["WALLET"],
    }),

    /** Ledger of a wallet (provider_rewards unless `walletType` is given). */
    getWalletTransactions: builder.query<
      T_paged<T_wallet_transaction>,
      T_wallet_transactions_args
    >({
      query: (args) => ({
        url: "/wallet/transactions",
        method: "GET",
        params: cleanParams({ walletType: "provider_rewards", ...args }),
      }),
      transformResponse: toPage(toTransaction),
      providesTags: ["WALLET"],
    }),

    /** People the user referred, in a program (provider by default). */
    getReferredUsers: builder.query<
      T_paged<T_referred_user>,
      T_referred_users_args
    >({
      query: (args) => ({
        url: "/referrals/me/referred-users",
        method: "GET",
        params: cleanParams({ program: "provider", ...args }),
      }),
      transformResponse: toPage(toReferredUser),
      providesTags: ["REFERRAL"],
    }),

    /** Emails the referral link to a friend; resolves to the API's message. */
    sendReferralInvite: builder.mutation<string, T_referral_invite>({
      query: (body) => ({ url: "/referrals/invite", method: "POST", body }),
      transformResponse: (response: unknown) =>
        str(obj(response).message) || "Invitation sent successfully!",
    }),

    /** Paginated withdrawal history (GET /wallet/withdrawals). */
    getWalletWithdrawals: builder.query<
      T_paged<T_wallet_withdrawal>,
      T_wallet_withdrawals_args
    >({
      query: ({ page, limit }) => ({
        url: "/wallet/withdrawals",
        method: "GET",
        params: { page, limit },
      }),
      transformResponse: toWithdrawalsPage,
      providesTags: ["WALLET"],
    }),

    /** Request a payout from available balance (POST /wallet/withdrawals). */
    requestWithdrawal: builder.mutation<string, T_withdrawal_request>({
      query: (body) => ({
        url: "/wallet/withdrawals",
        method: "POST",
        body,
      }),
      transformResponse: (response: unknown) =>
        str(obj(response).message) ||
        "Withdrawal request submitted successfully!",
      invalidatesTags: (_result, error) => (error ? [] : ["WALLET"]),
    }),
  }),
});

export const {
  useGetReferralSummaryQuery,
  useGetReferralProgressQuery,
  useGetWalletSummaryQuery,
  useGetWalletRewardsQuery,
  useGetWalletTransactionsQuery,
  useGetReferredUsersQuery,
  useSendReferralInviteMutation,
  useGetWalletWithdrawalsQuery,
  useRequestWithdrawalMutation,
} = walletApi;
