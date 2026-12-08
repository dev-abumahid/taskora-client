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
};
