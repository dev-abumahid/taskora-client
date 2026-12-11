import type { T_create_job_request } from "@/types/post-task";
import type { TaskPreview } from "./task-preview-dialog";
import {
  buildDateLabel,
  DAY_OPTIONS,
  DURATION_OPTIONS,
  isRecurring,
  optionLabel,
  type PostTaskFormValues,
} from "./post-task-options";

/** POST /jobs body from valid form values (CreateJobRequest.toJson). */
export function buildCreateJobRequest(
  values: PostTaskFormValues,
): T_create_job_request {
  const recurring = isRecurring(values.serviceDuration);
  const timeSlot = values.timeMode === "time_slot";
  const customDays = recurring && values.frequency === "custom";

  return {
    title: values.title.trim(),
    description: values.description.trim(),
    categoryId: values.category?.id ?? "",
    locationText: values.location.trim(),
    serviceDuration: values.serviceDuration,
    startDate: values.startDate,
    isFlexibleTime: !timeSlot,
    budgetPrice: Number.parseFloat(values.budget) || 0,
    photos: values.photos.map((photo, index) => ({
      fileUrl: photo.fileUrl,
      sortOrder: index,
    })),
    ...(recurring && values.endDate ? { endDate: values.endDate } : {}),
    ...(timeSlot && values.startTime ? { startTime: values.startTime } : {}),
    ...(timeSlot && values.endTime ? { endTime: values.endTime } : {}),
    ...(recurring
      ? {
          frequency: values.frequency,
          budgetPeriod: values.budgetPeriod,
          totalHours: Number.parseFloat(values.totalHours),
          totalHoursPeriod: values.totalHoursPeriod,
        }
      : {}),
    ...(customDays && values.selectedDays.length > 0
      ? {
          scheduledDays: [...values.selectedDays]
            .sort((a, b) => a - b)
            .map((index) => DAY_OPTIONS[index].value),
        }
      : {}),
  };
}

/** What the "Preview Your Service" dialog shows. */
export function buildTaskPreview(values: PostTaskFormValues): TaskPreview {
  return {
    title: values.title.trim(),
    location: values.location.trim(),
    category: values.category?.name ?? "",
    duration: optionLabel(DURATION_OPTIONS, values.serviceDuration),
    dateLabel: buildDateLabel(values),
    budget: `$${Number.parseFloat(values.budget) || 0}`,
    description: values.description.trim(),
    photos: values.photos,
  };
}
