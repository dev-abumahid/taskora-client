import type {
  T_admin_categories_page,
  T_admin_category,
  T_admin_category_input,
  T_admin_category_skill,
} from "@/types/admin-category";

type RawRecord = Record<string, unknown>;

const isRecord = (value: unknown): value is RawRecord =>
  typeof value === "object" && value !== null && !Array.isArray(value);

const text = (value: unknown) =>
  value === null || value === undefined ? "" : String(value).trim();

const optional = (value: unknown) => text(value) || undefined;

/** Accepts a string array or a newline-separated string. */
const textList = (value: unknown): string[] => {
  const parts = Array.isArray(value)
    ? value
    : typeof value === "string"
      ? value.split("\n")
      : [];
  return parts.map(text).filter(Boolean);
};

const count = (value: unknown) =>
  typeof value === "number" && Number.isFinite(value) ? value : undefined;

export function toAdminCategory(raw: unknown): T_admin_category {
  const value = isRecord(raw) ? raw : {};
  return {
    id: text(value.id),
    name: text(value.name),
    iconUrl: optional(value.icon_url),
    bannerUrl: optional(value.banner_url),
    mcc: optional(value.mcc),
    services: textList(value.marketing_service_list),
    skills: textList(value.skills),
    cover: optional(value.cover),
    subCover: optional(value.subCover),
    createdAt: optional(value.createdAt),
    updatedAt: optional(value.updatedAt),
  };
}

export function toAdminCategorySkill(raw: unknown): T_admin_category_skill {
  const value = isRecord(raw) ? raw : {};
  return {
    id: text(value.id),
    name: text(value.name),
    categoryId: text(value.categoryId ?? value.category_id),
  };
}

export const toAdminCategorySkills = (raw: unknown) =>
  Array.isArray(raw) ? raw.filter(isRecord).map(toAdminCategorySkill) : [];

/**
 * The list comes either as a bare array (no total, so "more" is guessed from
 * a full page) or as `{items, total, page, limit, totalPages}`.
 */
export function toAdminCategoriesPage(
  raw: unknown,
  page: number,
  limit: number,
): T_admin_categories_page {
  if (Array.isArray(raw)) {
    const items = raw.map(toAdminCategory);
    const hasMore = items.length >= limit;
    return {
      items,
      total: items.length,
      page,
      limit,
      totalPages: hasMore ? page + 1 : page,
      hasMore,
      hasExactTotal: false,
    };
  }

  const value = isRecord(raw) ? raw : {};
  const list = value.items ?? value.data ?? value.categories;
  const items = Array.isArray(list) ? list.map(toAdminCategory) : [];
  const total = count(value.total);
  const parsedPage = count(value.page) ?? page;
  const parsedLimit = count(value.limit) ?? limit;
  const totalPages =
    count(value.totalPages) ??
    Math.max(Math.ceil((total ?? items.length) / parsedLimit), 1);
  const hasMore =
    value.totalPages !== undefined
      ? parsedPage < totalPages
      : total !== undefined
        ? parsedPage * parsedLimit < total
        : items.length >= parsedLimit;

  return {
    items,
    total: total ?? items.length,
    page: parsedPage,
    limit: parsedLimit,
    totalPages,
    hasMore,
    hasExactTotal: total !== undefined,
  };
}

const clean = (values: string[]) => values.map(text).filter(Boolean);

/** Body for POST (with `skills`) or PUT (without) /categories. */
export function toCategoryPayload(
  input: T_admin_category_input,
  includeSkills: boolean,
) {
  const media = {
    mcc: optional(input.mcc),
    icon_url: optional(input.iconUrl),
    banner_url: optional(input.bannerUrl),
    cover: optional(input.cover),
    subCover: optional(input.subCover),
  };
  return {
    name: input.name.trim(),
    marketing_service_list: clean(input.services).join("\n"),
    ...(includeSkills ? { skills: clean(input.skills) } : {}),
    ...Object.fromEntries(
      Object.entries(media).filter(([, value]) => value !== undefined),
    ),
  };
}
