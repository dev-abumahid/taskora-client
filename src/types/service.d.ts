export interface JobCategory {
  id: string;
  name: string;
}

export type ServiceDuration = "single_task" | (string & {});

export interface Job {
  id: string;
  jobRef: string;
  title: string;
  description: string;
  budgetPrice: number;
  currency: string;
  locationText: string;
  category: JobCategory;
  serviceDuration: ServiceDuration;
  createdAt: string; // ISO 8601 timestamp
}

/** GET /jobs/explore response data. */
export type T_public_job = {
  items: Job[];
  total: number;
  page: number;
  limit: number;
  totalPages: number;
};

/** Query params accepted by GET /jobs/explore (JobQueryDto on the server). */
export type T_job_query = {
  page?: number;
  limit?: number;
  search?: string;
  locationText?: string;
  categoryId?: string;
  minPrice?: number;
  maxPrice?: number;
};
