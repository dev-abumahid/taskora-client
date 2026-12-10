import type {
  T_admin_categories_page,
  T_admin_categories_query,
  T_admin_category,
  T_admin_category_input,
  T_admin_category_skill,
} from "@/types/admin-category";
import { baseApi } from "../baseApi";
import {
  toAdminCategoriesPage,
  toAdminCategory,
  toAdminCategorySkill,
  toAdminCategorySkills,
  toCategoryPayload,
} from "./admin-category-normalize";

type Envelope = { data?: unknown };

const LIST_TAG = { type: "CATEGORY", id: "ADMIN_LIST" } as const;

/** Skill changes alter the skill counts shown in the list. */
const skillTags = (categoryId: string) => [
  { type: "CATEGORY_SKILL" as const, id: categoryId },
  LIST_TAG,
];

const adminCategoryApi = baseApi.injectEndpoints({
  endpoints: (builder) => ({
    /** Paged, searchable category list, sorted by name. */
    getAdminCategories: builder.query<
      T_admin_categories_page,
      T_admin_categories_query
    >({
      query: ({ page, limit, search }) => ({
        url: "/categories",
        method: "GET",
        params: {
          page,
          limit,
          sortBy: "name",
          order: "ASC",
          ...(search ? { search } : {}),
        },
      }),
      transformResponse: (response: Envelope, _meta, { page, limit }) =>
        toAdminCategoriesPage(response.data, page, limit),
      providesTags: [LIST_TAG],
    }),

    getAdminCategory: builder.query<T_admin_category, string>({
      query: (id) => ({ url: `/categories/${id}`, method: "GET" }),
      transformResponse: (response: Envelope) => toAdminCategory(response.data),
      providesTags: (_result, _error, id) => [{ type: "CATEGORY", id }],
    }),

    createCategory: builder.mutation<T_admin_category, T_admin_category_input>({
      query: (input) => ({
        url: "/categories",
        method: "POST",
        body: toCategoryPayload(input, true),
      }),
      transformResponse: (response: Envelope) =>
        toAdminCategory(response.data ?? response),
      invalidatesTags: ["CATEGORY"],
    }),

    /** Skills are left out; they have their own endpoints. */
    updateCategory: builder.mutation<
      T_admin_category,
      { id: string; input: T_admin_category_input }
    >({
      query: ({ id, input }) => ({
        url: `/categories/${id}`,
        method: "PUT",
        body: toCategoryPayload(input, false),
      }),
      transformResponse: (response: Envelope) =>
        toAdminCategory(response.data ?? response),
      invalidatesTags: ["CATEGORY"],
    }),

    deleteCategory: builder.mutation<void, string>({
      query: (id) => ({ url: `/categories/${id}`, method: "DELETE" }),
      invalidatesTags: ["CATEGORY"],
    }),

    getCategorySkills: builder.query<T_admin_category_skill[], string>({
      query: (categoryId) => ({
        url: `/categories/all-skills/${categoryId}`,
        method: "GET",
      }),
      transformResponse: (response: Envelope) =>
        toAdminCategorySkills(response.data),
      providesTags: (_result, _error, categoryId) => [
        { type: "CATEGORY_SKILL", id: categoryId },
      ],
    }),

    /** The body is a bare JSON array of skill names. */
    addCategorySkills: builder.mutation<
      T_admin_category_skill[],
      { categoryId: string; skills: string[] }
    >({
      query: ({ categoryId, skills }) => ({
        url: `/categories/add-skill/${categoryId}`,
        method: "POST",
        body: skills.map((skill) => skill.trim()).filter(Boolean),
      }),
      transformResponse: (response: Envelope) =>
        toAdminCategorySkills(response.data),
      invalidatesTags: (_result, _error, { categoryId }) =>
        skillTags(categoryId),
    }),

    updateCategorySkill: builder.mutation<
      T_admin_category_skill,
      { categoryId: string; skillId: string; name: string }
    >({
      query: ({ skillId, name }) => ({
        url: `/categories/update-skill/${skillId}`,
        method: "PUT",
        body: { name: name.trim() },
      }),
      transformResponse: (response: Envelope) =>
        toAdminCategorySkill(response.data ?? response),
      invalidatesTags: (_result, _error, { categoryId }) =>
        skillTags(categoryId),
    }),

    deleteCategorySkill: builder.mutation<
      void,
      { categoryId: string; skillId: string }
    >({
      query: ({ skillId }) => ({
        url: `/categories/delete-skill/${skillId}`,
        method: "DELETE",
      }),
      invalidatesTags: (_result, _error, { categoryId }) =>
        skillTags(categoryId),
    }),
  }),
});

export const {
  useGetAdminCategoriesQuery,
  useGetAdminCategoryQuery,
  useCreateCategoryMutation,
  useUpdateCategoryMutation,
  useDeleteCategoryMutation,
  useGetCategorySkillsQuery,
  useAddCategorySkillsMutation,
  useUpdateCategorySkillMutation,
  useDeleteCategorySkillMutation,
} = adminCategoryApi;
