export type T_blog_article = {
  id: string;
  title: string;
  shortDesc: string;
  category: string;
  coverImage: string;
  createdAt: string; // ISO 8601 timestamp
  readingTime: number; // minutes
};

export type T_blog_list = {
  items: T_blog_article[];
  page: number;
  total: number;
  totalPages: number;
};

export type T_blog_query = {
  page?: number;
  limit?: number;
  search?: string;
  category?: string;
  sortBy?: string;
  order?: "ASC" | "DESC";
};

/** GET /blogs/:id — an article with its Markdown body. */
export type T_blog_detail = T_blog_article & {
  description: string;
};

/** Editable article fields (POST / PUT body; PATCH sends a subset). */
export type T_blog_fields = {
  title: string;
  shortDesc: string;
  category: string;
  readingTime: number;
  coverImage: string;
  /** Markdown. */
  description: string;
};
