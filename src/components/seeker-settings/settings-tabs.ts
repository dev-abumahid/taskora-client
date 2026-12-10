export const SEEKER_SETTINGS_TABS = [
  { value: "profile", label: "Profile" },
  { value: "password", label: "Password" },
  { value: "cards", label: "Cards" },
  { value: "notifications", label: "Notifications" },
] as const;

export type T_seeker_settings_tab =
  (typeof SEEKER_SETTINGS_TABS)[number]["value"];

export const SEEKER_SETTINGS_TAB_VALUES = SEEKER_SETTINGS_TABS.map(
  (tab) => tab.value,
);
