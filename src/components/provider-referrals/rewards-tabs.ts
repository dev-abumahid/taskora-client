export const REWARDS_TABS = [
  { value: "rewards", label: "Reward History" },
  { value: "transactions", label: "Transactions" },
  { value: "referred", label: "Referred Providers" },
] as const;

export type T_rewards_tab = (typeof REWARDS_TABS)[number]["value"];

export const REWARDS_TAB_VALUES = REWARDS_TABS.map((tab) => tab.value);
