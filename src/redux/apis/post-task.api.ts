import type { ApiResponse } from "@/types/global.types";
import type {
  T_ai_analysis_response,
  T_ai_category,
  T_create_job_request,
} from "@/types/post-task";
import { fetchBaseQuery } from "@reduxjs/toolkit/query/react";
import { baseApi } from "../baseApi";

const AI_BASE_URL =
  (import.meta.env.VITE_AI_BASE_URL as string | undefined) ||
  "https://ai.taskoraservices.com.au";

/** The AI service is a separate host and needs no auth. */
const aiBaseQuery = fetchBaseQuery({ baseUrl: AI_BASE_URL });

const postTaskApi = baseApi.injectEndpoints({
  endpoints: (builder) => ({
    /** Posts a new service request (POST /jobs). */
    createJob: builder.mutation<ApiResponse<unknown>, T_create_job_request>({
      query: (body) => ({ url: "/jobs", method: "POST", body }),
      invalidatesTags: ["MY_REQUEST"],
    }),

    /** Category suggestions for a task description (Taskora AI /analyze). */
    analyzeTaskDescription: builder.mutation<T_ai_category[], string>({
      queryFn: async (problem, api, extraOptions) => {
        const result = await aiBaseQuery(
          { url: "/analyze", method: "POST", body: { problem } },
          api,
          extraOptions,
        );
        if (result.error) return { error: result.error };
        const body = result.data as T_ai_analysis_response | undefined;
        return { data: body?.data?.suggested_categories ?? [] };
      },
    }),
  }),
});

export const { useCreateJobMutation, useAnalyzeTaskDescriptionMutation } =
  postTaskApi;
