import type {
  T_frequency,
  T_hours_period,
  T_service_detail,
  T_service_duration,
  T_update_job,
} from "@/types/seeker";
import {
  DURATION_OPTIONS,
  toDateInput,
  toTimeInput,
} from "./service-details-utils";

/** The edit form's fields (_EditFormState in Flutter). */
export type EditServiceValues = {
  title: string;
  description: string;
  categoryId: string;
  budget: string;
  locationText: string;
  serviceDuration: T_service_duration;
  totalHours: string;
  totalHoursPeriod: T_hours_period;
  frequency: T_frequency;
  scheduledDays: string[];
  startDate: string;
  endDate: string;
  isFlexibleTime: boolean;
  startTime: string;
  endTime: string;
  photoUrls: string[];
  newPhotos: File[];
};

function oneOf<T extends string>(
  value: string | null | undefined,
  options: readonly T[],
  fallback: T,
): T {
  return options.find((option) => option === value) ?? fallback;
}

export function toEditValues(service: T_service_detail): EditServiceValues {
  const frequency = oneOf(service.frequency, ["daily", "custom"], "daily");
  const scheduledDays = service.scheduledDays ?? [];
  const startDate = service.startDate
    ? toDateInput(new Date(service.startDate))
    : toDateInput(new Date());

  return {
    title: service.title,
    description: service.description,
    categoryId: service.category?.id ?? "",
    budget: String(service.budgetPrice ?? ""),
    locationText: service.locationText,
    serviceDuration: oneOf(
      service.serviceDuration,
      DURATION_OPTIONS.map((option) => option.value),
      "single_task",
    ),
    totalHours: String(service.totalHours ?? 0),
    totalHoursPeriod: oneOf(
      service.totalHoursPeriod,
      ["weekly", "fortnightly", "monthly"],
      "weekly",
    ),
    frequency,
    scheduledDays:
      frequency === "custom" && scheduledDays.length === 0
        ? ["monday"]
        : scheduledDays,
    startDate,
    endDate: service.endDate ? toDateInput(new Date(service.endDate)) : "",
    isFlexibleTime: service.isFlexibleTime ?? true,
    startTime: toTimeInput(service.startTime, "09:00"),
    endTime: toTimeInput(service.endTime, "17:00"),
    photoUrls: service.photos
      .slice()
      .sort((a, b) => a.sortOrder - b.sortOrder)
      .map((photo) => photo.fileUrl),
    newPhotos: [],
  };
}

/** PUT /jobs/{id} body; `uploadedUrls` are the new photos, already uploaded. */
export function toUpdateBody(
  values: EditServiceValues,
  uploadedUrls: string[],
): T_update_job {
  const singleTask = values.serviceDuration === "single_task";
  const budget = Number.parseFloat(values.budget);

  return {
    title: values.title.trim(),
    description: values.description.trim(),
    categoryId: values.categoryId,
    locationText: values.locationText.trim(),
    serviceDuration: values.serviceDuration,
    startDate: values.startDate,
    isFlexibleTime: values.isFlexibleTime,
    photos: [...values.photoUrls, ...uploadedUrls].map((fileUrl, index) => ({
      fileUrl,
      sortOrder: index,
    })),
    ...(Number.isFinite(budget) && { budgetPrice: budget }),
    ...(!values.isFlexibleTime && {
      startTime: values.startTime,
      endTime: values.endTime,
    }),
    ...(!singleTask && {
      endDate: values.endDate,
      frequency: values.frequency,
      scheduledDays: values.frequency === "daily" ? [] : values.scheduledDays,
      totalHours: Number(values.totalHours),
      totalHoursPeriod: values.totalHoursPeriod,
    }),
  };
}
