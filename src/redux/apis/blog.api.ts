import type { T_blog_list, T_blog_query } from "@/types/blog";
import type { ApiResponse } from "@/types/global.types";
import { baseApi } from "../baseApi";

const blogApi = baseApi.injectEndpoints({
  endpoints: (builder) => ({
    getBlogs: builder.query<ApiResponse<T_blog_list>, T_blog_query | void>({
      query: (params) => ({
        url: "/blogs",
        method: "GET",
        params: params ?? undefined,
      }),
      providesTags: ["BLOG"],
    }),
  }),
});

export const { useGetBlogsQuery } = blogApi;
