import type {
  T_blog_detail,
  T_blog_fields,
  T_blog_list,
  T_blog_query,
} from "@/types/blog";
import type { ApiResponse } from "@/types/global.types";
import { baseApi } from "../baseApi";

export type T_blog_update = {
  id: string;
  /** PUT when every field changed, else PATCH with only the changes. */
  method: "PUT" | "PATCH";
  body: Partial<T_blog_fields>;
};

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

    getBlog: builder.query<T_blog_detail, string>({
      query: (id) => ({
        url: `/blogs/${encodeURIComponent(id)}`,
        method: "GET",
      }),
      transformResponse: (response: ApiResponse<T_blog_detail>) =>
        response.data,
      providesTags: (_result, _error, id) => [{ type: "BLOG", id }],
    }),

    createBlog: builder.mutation<void, T_blog_fields>({
      query: (body) => ({ url: "/blogs", method: "POST", body }),
      invalidatesTags: ["BLOG"],
    }),

    updateBlog: builder.mutation<void, T_blog_update>({
      query: ({ id, method, body }) => ({
        url: `/blogs/${encodeURIComponent(id)}`,
        method,
        body,
      }),
      invalidatesTags: ["BLOG"],
    }),

    deleteBlog: builder.mutation<void, string>({
      query: (id) => ({
        url: `/blogs/${encodeURIComponent(id)}`,
        method: "DELETE",
      }),
      invalidatesTags: ["BLOG"],
    }),
  }),
});

export const {
  useGetBlogsQuery,
  useGetBlogQuery,
  useCreateBlogMutation,
  useUpdateBlogMutation,
  useDeleteBlogMutation,
} = blogApi;
