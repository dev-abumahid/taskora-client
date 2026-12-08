import type { ApiResponse } from "@/types/global.types";
import type { T_job_query, T_public_job } from "@/types/service";
import { baseApi } from "../baseApi";

const jobApi = baseApi.injectEndpoints({
  endpoints: (builder) => ({
    getAllPublicJob: builder.query<
      ApiResponse<T_public_job>,
      T_job_query | void
    >({
      query: (params) => ({
        url: "/jobs/explore",
        method: "GET",
        params: params ?? undefined,
      }),
      providesTags: ["JOB"],
    }),
  }),
});

export const { useGetAllPublicJobQuery } = jobApi;
