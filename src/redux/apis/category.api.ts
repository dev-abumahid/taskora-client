import type { T_global_category } from "@/types/category";
import type { ApiResponse } from "@/types/global.types";
import { baseApi } from "../baseApi";

export type T_category_query = {
  page?: number;
  limit?: number;
  featured?: boolean;
  sortBy?: string;
  order?: "ASC" | "DESC";
};

/** Query used by the landing page sections (featured categories, A–Z). */
export const FEATURED_CATEGORY_QUERY: T_category_query = {
  featured: true,
  sortBy: "name",
  order: "ASC",
};

/** Every category, newest first (Categories page). */
export const ALL_CATEGORY_QUERY: T_category_query = {
  page: 1,
  limit: 100,
  sortBy: "name",
  order: "ASC",
};

const categoryApi = baseApi.injectEndpoints({
  endpoints: (builder) => ({
    getAllPublicCategory: builder.query<
      ApiResponse<T_global_category[]>,
      T_category_query | void
    >({
      query: (params) => ({
        url: "/categories",
        method: "GET",
        params: params ?? undefined,
      }),
      providesTags: ["CATEGORY"],
    }),
  }),
});

export const { useGetAllPublicCategoryQuery } = categoryApi;
