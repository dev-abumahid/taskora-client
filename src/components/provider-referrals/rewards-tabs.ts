export const REWARDS_TAB_VALUES = ["rewards", "transactions", "referred"] as const;

export type T_rewards_tab = (typeof REWARDS_TAB_VALUES)[number];
