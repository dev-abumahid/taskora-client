import { BLOG_CATEGORIES } from "@/components/blog/blog-filters";
import type { T_blog_update } from "@/redux/apis/blog.api";
import type { T_blog_detail, T_blog_fields } from "@/types/blog";

export type BlogFormValues = {
  title: string;
  shortDesc: string;
  category: string;
  readingTime: string;
  coverImage: string;
  /** A picked image, uploaded when the article is saved. */
  coverFile: File | null;
  /** Markdown. */
  description: string;
};

/** The fixed blog categories (without "All"). */
export const BLOG_CATEGORY_OPTIONS = BLOG_CATEGORIES.map(
  ({ value }) => value,
).filter(Boolean);

export function toBlogFormValues(article?: T_blog_detail): BlogFormValues {
  return {
    title: article?.title ?? "",
    shortDesc: article?.shortDesc ?? "",
    category: article?.category ?? "",
    readingTime: article ? String(article.readingTime) : "",
    coverImage: article?.coverImage ?? "",
    coverFile: null,
    description: article?.description ?? "",
  };
}

/**
 * A cover URL must be a public http(s) address. A signed Azure link expires,
 * so it is only accepted when it is the article's existing cover.
 */
export function coverUrlError(value: string, original?: string) {
  let url: URL;
  try {
    url = new URL(value.trim());
  } catch {
    return "Choose an image or enter a public image URL";
  }
  if (!["http:", "https:"].includes(url.protocol) || !url.hostname) {
    return "Choose an image or enter a public image URL";
  }
  if (
    url.hostname.endsWith(".blob.core.windows.net") &&
    url.searchParams.has("sig") &&
    value !== original
  ) {
    return "Use the permanent public image URL or choose a file.";
  }
  return null;
}

export function toBlogFields(
  values: BlogFormValues,
  coverImage: string,
): T_blog_fields {
  return {
    title: values.title.trim(),
    shortDesc: values.shortDesc.trim(),
    category: values.category,
    readingTime: Number.parseInt(values.readingTime.trim(), 10),
    coverImage: coverImage.trim(),
    description: values.description.trimEnd(),
  };
}

/**
 * What to send for an edit: nothing when unchanged, PUT when every field
 * changed, otherwise PATCH with only the changed fields.
 */
export function blogChanges(
  original: T_blog_detail,
  fields: T_blog_fields,
): T_blog_update | null {
  const keys = Object.keys(fields) as (keyof T_blog_fields)[];
  const changed = keys.filter((key) => fields[key] !== original[key]);
  if (changed.length === 0) return null;
  if (changed.length === keys.length) {
    return { id: original.id, method: "PUT", body: fields };
  }
  return {
    id: original.id,
    method: "PATCH",
    body: Object.fromEntries(changed.map((key) => [key, fields[key]])),
  };
}
