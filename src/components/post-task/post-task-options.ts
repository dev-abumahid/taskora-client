/** Options and helpers ported from post_task_page.dart. */

export type Option = { label: string; value: string };

/** "single_task" shows one date; the others add end date, frequency, hours. */
export const DURATION_OPTIONS: Option[] = [
  { label: "Single Task", value: "single_task" },
  { label: "1 Month", value: "1_month" },
  { label: "3 Months", value: "3_months" },
  { label: "6 Months", value: "6_months" },
];

export const TIME_MODE_OPTIONS: Option[] = [
  { label: "I am Flexible", value: "flexible" },
  { label: "Time Slot", value: "time_slot" },
];

export const FREQUENCY_OPTIONS: Option[] = [
  { label: "Daily", value: "daily" },
  { label: "Custom", value: "custom" },
];

export const PERIOD_OPTIONS: Option[] = [
  { label: "Weekly", value: "weekly" },
  { label: "Fortnightly", value: "fortnightly" },
  { label: "Monthly", value: "monthly" },
];

export const DAY_OPTIONS: Option[] = [
  { label: "Monday", value: "monday" },
  { label: "Tuesday", value: "tuesday" },
  { label: "Wednesday", value: "wednesday" },
  { label: "Thursday", value: "thursday" },
  { label: "Friday", value: "friday" },
  { label: "Saturday", value: "saturday" },
  { label: "Sunday", value: "sunday" },
];

/** Money / hours: digits with up to two decimals. */
export const DECIMAL_PATTERN = /^\d*\.?\d{0,2}$/;

export type PostTaskCategory = {
  id: string;
  name: string;
  /** Picked from the AI suggestions rather than the category list. */
  fromAi: boolean;
};

export type PostTaskPhoto = {
  /** Blob URL once uploaded; empty while only on this device. */
  fileUrl: string;
  fileName: string;
  /** Data URL for the preview (and the draft) before upload. */
  previewUrl: string;
};

export type PostTaskFormValues = {
  title: string;
  description: string;
  category: PostTaskCategory | null;
  serviceDuration: string;
  /** yyyy-MM-dd */
  startDate: string;
  endDate: string;
  timeMode: string;
  /** HH:mm */
  startTime: string;
  endTime: string;
  frequency: string;
  /** Indexes into DAY_OPTIONS. */
  selectedDays: number[];
  budgetPeriod: string;
  budget: string;
  totalHoursPeriod: string;
  totalHours: string;
  location: string;
  photos: PostTaskPhoto[];
};

export const DEFAULT_POST_TASK_VALUES: PostTaskFormValues = {
  title: "",
  description: "",
  category: null,
  serviceDuration: "single_task",
  startDate: "",
  endDate: "",
  timeMode: "flexible",
  startTime: "",
  endTime: "",
  frequency: "daily",
  selectedDays: [],
  budgetPeriod: "weekly",
  budget: "",
  totalHoursPeriod: "weekly",
  totalHours: "",
  location: "",
  photos: [],
};

export const isRecurring = (duration: string) => duration !== "single_task";

export function optionLabel(options: Option[], value: string) {
  return options.find((option) => option.value === value)?.label ?? value;
}

/** Local date as yyyy-MM-dd. */
export function toDateInput(date: Date) {
  const pad = (n: number) => String(n).padStart(2, "0");
  return `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())}`;
}

function fromDateInput(value: string) {
  const [year, month, day] = value.split("-").map(Number);
  return new Date(year, month - 1, day);
}

const MONTHS_BY_DURATION: Record<string, number> = {
  "1_month": 1,
  "3_months": 3,
  "6_months": 6,
};

/** End date implied by the duration, or "" for a single task. */
export function autoEndDate(startDate: string, duration: string) {
  const months = MONTHS_BY_DURATION[duration];
  if (!startDate || !months) return "";
  const start = fromDateInput(startDate);
  return toDateInput(
    new Date(start.getFullYear(), start.getMonth() + months, start.getDate()),
  );
}

const shortDate = (value: string) =>
  new Intl.DateTimeFormat("en-AU", { day: "numeric", month: "short" }).format(
    fromDateInput(value),
  );

/** "From 10 Jun" or "From 10 Jun – 30 Jun · Fri, Sat" for the preview. */
export function buildDateLabel(values: PostTaskFormValues) {
  if (!values.startDate) return "";
  const start = shortDate(values.startDate);
  if (!isRecurring(values.serviceDuration) || !values.endDate) {
    return `From ${start}`;
  }
  const end = shortDate(values.endDate);
  if (values.frequency !== "custom" || values.selectedDays.length === 0) {
    return `From ${start} – ${end}`;
  }
  const days = [...values.selectedDays]
    .sort((a, b) => a - b)
    .map((index) => DAY_OPTIONS[index].label.slice(0, 3))
    .join(", ");
  return `From ${start} – ${end} · ${days}`;
}
