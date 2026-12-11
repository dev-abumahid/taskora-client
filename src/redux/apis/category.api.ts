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

/** Page size of the searchable category picker (AppConstants.defaultLimitSize). */
const CATEGORY_PAGE_SIZE = 30;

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

    /** Categories A–Z, page by page, optionally filtered by name. */
    searchCategories: builder.infiniteQuery<
      ApiResponse<T_global_category[]>,
      string,
      number
    >({
      infiniteQueryOptions: {
        initialPageParam: 1,
        getNextPageParam: (lastPage, _all, lastPageParam) =>
          (lastPage.data?.length ?? 0) >= CATEGORY_PAGE_SIZE
            ? lastPageParam + 1
            : undefined,
      },
      query: ({ queryArg: search, pageParam }) => ({
        url: "/categories",
        method: "GET",
        params: {
          page: pageParam,
          limit: CATEGORY_PAGE_SIZE,
          sortBy: "name",
          order: "ASC",
          ...(search ? { search } : {}),
        },
      }),
      providesTags: ["CATEGORY"],
    }),
  }),
});

export const {
  useGetAllPublicCategoryQuery,
  useSearchCategoriesInfiniteQuery,
} = categoryApi;
