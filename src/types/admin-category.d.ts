/** A category as the admin sees it (GET /categories, /categories/:id). */
export type T_admin_category = {
  id: string;
  name: string;
  iconUrl?: string;
  bannerUrl?: string;
  /** Merchant category code. */
  mcc?: string;
  /** `marketing_service_list`, one service per line. */
  services: string[];
  skills: string[];
  cover?: string;
  subCover?: string;
  createdAt?: string;
  updatedAt?: string;
};

/** A skill row from GET /categories/all-skills/:categoryId. */
export type T_admin_category_skill = {
  id: string;
  name: string;
  categoryId: string;
};

export type T_admin_categories_query = {
  page: number;
  limit: number;
  search?: string;
};

export type T_admin_categories_page = {
  items: T_admin_category[];
  total: number;
  page: number;
  limit: number;
  totalPages: number;
  hasMore: boolean;
  /** False when the API sent a bare array, so `total` is only this page. */
  hasExactTotal: boolean;
};

/** Fields of the create / edit form, before they become the API payload. */
export type T_admin_category_input = {
  name: string;
  mcc?: string;
  services: string[];
  /** Sent on create only; edits use the skill endpoints. */
  skills: string[];
  iconUrl?: string;
  bannerUrl?: string;
  cover?: string;
  subCover?: string;
};
