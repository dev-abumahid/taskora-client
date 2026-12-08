import { PATHS } from "@/routes/paths";

export type FooterLink = { label: string; to: string };

export const FOOTER_COLUMNS: { title: string; links: FooterLink[] }[] = [
  {
    title: "Platform",
    links: [
      { label: "Browse Service", to: PATHS.browseServices },
      { label: "Blog", to: PATHS.blog },
      { label: "How It Works", to: PATHS.howItWorks },
      { label: "Categories", to: PATHS.categories },
      { label: "Referral Program", to: PATHS.referralProgram },
    ],
  },
  {
    title: "Support",
    links: [
      { label: "Help Centre", to: PATHS.helpCentre },
      { label: "FAQ", to: PATHS.faq },
      { label: "Trust & Safety", to: PATHS.trustSafety },
      { label: "Contact Us", to: PATHS.contactUs },
      { label: "About Us", to: PATHS.aboutUs },
    ],
  },
  {
    title: "Legal",
    links: [
      { label: "Terms of Service", to: PATHS.termsOfService },
      { label: "Privacy Policy", to: PATHS.privacyPolicy },
      { label: "GST Information", to: PATHS.gstInformation },
      { label: "Insurance Policy", to: PATHS.insurancePolicy },
    ],
  },
];

export type SocialLink = {
  label: string;
  icon: string;
  /** Omitted while the channel is not live yet. */
  href?: string;
};

export const SOCIAL_LINKS: SocialLink[] = [
  {
    label: "Facebook",
    icon: "/icons/social/facebook.svg",
    href: "https://www.facebook.com/taskoras/",
  },
  {
    label: "Instagram",
    icon: "/icons/social/instagram.svg",
    href: "https://www.instagram.com/taskoras/",
  },
  {
    label: "TikTok",
    icon: "/icons/social/tiktok.svg",
    href: "https://www.tiktok.com/@taskoras",
  },
  {
    label: "YouTube",
    icon: "/icons/social/youtube.svg",
    href: "https://www.youtube.com/@taskoras",
  },
  { label: "Blog (coming soon)", icon: "/icons/social/blog.svg" },
];

export const COMPANY_ABN = "14 696 072 189";
