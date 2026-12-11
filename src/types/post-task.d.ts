/** A photo on POST /jobs. */
export type T_job_photo_request = {
  fileUrl: string;
  sortOrder: number;
};

/** Body for POST /jobs (create_job_request.dart). */
export type T_create_job_request = {
  title: string;
  description: string;
  categoryId: string;
  locationText: string;
  serviceDuration: string;
  /** yyyy-MM-dd */
  startDate: string;
  endDate?: string;
  isFlexibleTime: boolean;
  /** HH:mm */
  startTime?: string;
  endTime?: string;
  frequency?: string;
  scheduledDays?: string[];
  budgetPrice: number;
  budgetPeriod?: string;
  totalHours?: number;
  totalHoursPeriod?: string;
  photos: T_job_photo_request[];
};

/** A category suggested by the Taskora AI service. */
export type T_ai_category = {
  label: string;
  /** Category id. */
  value: string;
};

/** Response of POST {AI_BASE_URL}/analyze. */
export type T_ai_analysis_response = {
  data: {
    improved_description?: string;
    suggested_categories: T_ai_category[];
  };
};
