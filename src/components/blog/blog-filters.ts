import type { T_blog_query } from "@/types/blog";
import {
  Lightbulb,
  ListChecks,
  Megaphone,
  BriefcaseBusiness,
  Users,
  type LucideIcon,
} from "lucide-react";
import { useSearchParams } from "react-router";

export const ARTICLES_PER_PAGE = 4;

/** Fixed blog categories (same list as the Flutter app). "" means all. */
export const BLOG_CATEGORIES: { value: string; icon: LucideIcon }[] = [
  { value: "", icon: ListChecks },
  { value: "Tips & Guides", icon: Lightbulb },
  { value: "For Service Seekers", icon: Users },
  { value: "For Providers", icon: BriefcaseBusiness },
  { value: "Platform Updates", icon: Megaphone },
];

export const categoryLabel = (category: string) => category || "All Articles";

/** Query for one page of a category; shared so the sidebar counts reuse the cache. */
export const blogQuery = (
  category: string,
  page = 1,
  search = "",
): T_blog_query => ({
  page,
  limit: ARTICLES_PER_PAGE,
  ...(search && { search }),
  ...(category && { category }),
});

export type BlogFilters = { page: number; category: string; search: string };

/** Blog page, category and search, kept in the URL so results can be shared. */
export function useBlogFilters() {
  const [searchParams, setSearchParams] = useSearchParams();
  const page = Math.max(1, Number(searchParams.get("page")) || 1);
  const filters: BlogFilters = {
    page,
    category: searchParams.get("category") ?? "",
    search: searchParams.get("search") ?? "",
  };

  /** Changing the category or search goes back to page 1. */
  const setFilters = (next: Partial<BlogFilters>) => {
    setSearchParams(
      (current) => {
        const params = new URLSearchParams(current);
        const merged = { ...filters, page: next.page ?? 1, ...next };
        params.delete("page");
        if (merged.page > 1) params.set("page", String(merged.page));
        for (const key of ["category", "search"] as const) {
          const value = merged[key].trim();
          if (value) params.set(key, value);
          else params.delete(key);
        }
        return params;
      },
      { replace: true, preventScrollReset: true },
    );
  };

  return { filters, setFilters };
}
