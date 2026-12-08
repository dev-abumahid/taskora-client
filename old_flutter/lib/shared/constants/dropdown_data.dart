// ─── Service Duration options ─────────────────────────────────────────────────
// single_task  → only Start Date + Select Time (no Frequency/Days)
// other values → Start Date + End Date + Select Time + Frequency (+ Days if custom_day)
const durationOptions = ['Single Task', '1 Month', '3 Months', '6 Months'];
const durationValues = ['single_task', '1_month', '3_months', '6_months'];

// ─── Time Mode options ────────────────────────────────────────────────────────
// I am Flexible → no time slot row shown
// Time Slot     → start + end clock pickers appear below
const timeModeOptions = ['I am Flexible', 'Time Slot'];
const timeModeValues = ['flexible', 'time_slot'];

// ─── Frequency options ────────────────────────────────────────────────────────
const frequencyOptions = ['Daily', 'Custom'];
const frequencyValues = ['daily', 'custom'];

// ─── Period options ───────────────────────────────────────────────────────────
const periodOptions = ['Weekly', 'Fortnightly', 'Monthly'];
const periodValues = ['weekly', 'fortnightly', 'monthly'];

// ─── Day labels ───────────────────────────────────────────────────────────────
const dayLabels = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];
const dayValues = [
  'monday',
  'tuesday',
  'wednesday',
  'thursday',
  'friday',
  'saturday',
  'sunday',
];

final countries = <String>["AU"];

const countryCodes = <String>[
  '+61',
  '+1',
  '+44',
  '+64',
  '+91',
  '+49',
  '+33',
  '+81',
];
