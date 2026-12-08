import { PATHS } from "@/routes/paths";
import { Briefcase, Gift, Route, Users, type LucideIcon } from "lucide-react";

import type { FaqItem } from "@/components/shared/faq-list";

export type { FaqItem };

export const FAQ_ITEMS: FaqItem[] = [
  {
    question: "What is Taskora?",
    answer:
      "Taskora is an online marketplace that connects people who need help with trusted, skilled providers for everyday tasks, home jobs and more.",
  },
  {
    question: "How does Taskora work?",
    answer:
      "Post your task with a budget and timeline, compare offers from verified providers, choose the right person, and pay securely when the work is complete.",
  },
  {
    question: "Is it free to create an account?",
    answer:
      "Yes. Creating a Taskora account is free for both service seekers and providers. You only pay the clearly shown fees when you book or complete a task.",
  },
  {
    question: "What types of tasks can I post?",
    answer:
      "You can post cleaning, repairs, moving, gardening, assembly, creative, digital and many other everyday tasks, either locally or remotely.",
  },
  {
    question: "How do I find and hire a provider?",
    answer:
      "Publish your task and review provider profiles, ratings, experience, availability and offers. Select the provider who best fits your needs.",
  },
  {
    question: "How do payments work?",
    answer:
      "Your payment is processed securely and held safely by Taskora. Funds are released to the provider after the task has been completed.",
  },
  {
    question: "Are providers on Taskora verified?",
    answer:
      "Providers complete identity and profile checks. Their ratings, reviews and completed-task history help you choose with confidence.",
  },
  {
    question: "Can I leave a review after a task is completed?",
    answer:
      "Yes. Once a task is complete, you can rate your experience and leave a review to help other members of the Taskora community.",
  },
  {
    question: "What is the referral program?",
    answer:
      "Invite friends to Taskora with your personal referral link. Eligible referrals can unlock rewards for you and the people you invite.",
  },
  {
    question: "Can I use Taskora on my mobile device?",
    answer:
      "Yes. Taskora works on mobile, tablet and desktop, and the Taskora app lets you manage tasks, offers and messages on the go.",
  },
  {
    question: "How do I get help if I have an issue?",
    answer:
      "Our support team is ready to help with your account, task or payment. Contact support from the Help area in your Taskora account.",
  },
  {
    question: "How is my personal information protected?",
    answer:
      "Taskora uses secure systems and responsible privacy practices to protect your personal information and payment details.",
  },
];

export type ExploreItem = {
  icon: LucideIcon;
  title: string;
  subtitle: string;
  action: string;
  to: string;
};

export function buildExploreItems(referralReward?: number): ExploreItem[] {
  const referralSubtitle =
    referralReward && referralReward > 0
      ? `Invite friends and earn $${Math.trunc(referralReward)} rewards together.`
      : "Invite friends and earn rewards together.";

  return [
    {
      icon: Route,
      title: "How It Works",
      subtitle: "Five simple steps from posting a task to getting it done.",
      action: "Learn more",
      to: PATHS.howItWorks,
    },
    {
      icon: Briefcase,
      title: "Become a Provider",
      subtitle: "Turn your skills into income on your own schedule.",
      action: "Get started",
      to: PATHS.becomeProvider,
    },
    {
      icon: Users,
      title: "About Us",
      subtitle: "Meet Taskora and see what we stand for.",
      action: "Read our story",
      to: PATHS.aboutUs,
    },
    {
      icon: Gift,
      title: "Referral Program",
      subtitle: referralSubtitle,
      action: "See rewards",
      to: PATHS.referralProgram,
    },
  ];
}
