import { PATHS } from "@/routes/paths";

export type NavLinkItem = {
  label: string;
  to: string;
};

export const NAV_LINKS: NavLinkItem[] = [
  { label: "Categories", to: PATHS.categories },
  { label: "Explore Services", to: PATHS.browseServices },
  { label: "How it Works", to: PATHS.howItWorks },
  { label: "Referral", to: PATHS.referralProgram },
];
