import type { ApiResponse } from "@/types/global.types";
import type { T_referral_programs } from "@/types/referral";
import { baseApi } from "../baseApi";

const programApi = baseApi.injectEndpoints({
  endpoints: (builder) => ({
    getReferralPrograms: builder.query<ApiResponse<T_referral_programs>, void>({
      query: () => ({
        url: "/referrals/programs",
        method: "GET",
      }),
      providesTags: ["REFERRAL_PROGRAM"],
    }),
  }),
});

export const { useGetReferralProgramsQuery } = programApi;
