import type { FaqItem } from "@/components/shared/faq-list";
import { PATHS } from "@/routes/paths";
import {
  Armchair,
  BadgeCheck,
  Brush,
  Clock,
  Ellipsis,
  Hammer,
  Handshake,
  PawPrint,
  Search,
  ShieldCheck,
  Sparkles,
  Sprout,
  TrendingUp,
  Truck,
  UserPlus,
  Wallet,
  type LucideIcon,
} from "lucide-react";

/** Sign-up with the provider role picked. */
export const PROVIDER_SIGNUP_URL = `${PATHS.signup}?role=provider`;

type IconItem = { icon: LucideIcon; title: string; description: string };

export const HERO_BADGES: { icon: LucideIcon; label: string }[] = [
  { icon: Clock, label: "Flexible Work" },
  { icon: TrendingUp, label: "Grow Your Earnings" },
  { icon: ShieldCheck, label: "Safe & Trusted" },
];

export const PROCESS_STEPS: IconItem[] = [
  {
    icon: UserPlus,
    title: "Create Provider Profile",
    description: "Sign up, add your skills, experience and service areas.",
  },
  {
    icon: Search,
    title: "Browse Available Tasks",
    description: "Find tasks that match your skills, location and schedule.",
  },
  {
    icon: Handshake,
    title: "Submit Your Bid",
    description:
      "Send a competitive offer with your price, timeline and details.",
  },
  {
    icon: BadgeCheck,
    title: "Get Hired & Do the Job",
    description: "Get selected, complete the task and deliver great work.",
  },
  {
    icon: Wallet,
    title: "Receive Your Payment",
    description: "Get paid securely once the task is completed.",
  },
];

export const WHY_JOIN: IconItem[] = [
  {
    icon: Clock,
    title: "Earn on Your Terms",
    description: "Choose the tasks you want and work when it suits you.",
  },
  {
    icon: Search,
    title: "Find Real Opportunities",
    description: "Access a steady stream of local tasks across categories.",
  },
  {
    icon: ShieldCheck,
    title: "Work with Confidence",
    description: "Secure payments and clear communication you can trust.",
  },
  {
    icon: TrendingUp,
    title: "Build Your Reputation",
    description: "Get reviews, grow your profile and attract more clients.",
  },
];

export const OFFER_CHECKLIST = [
  "Set your own price",
  "Be flexible with timing",
  "Discuss details with the client",
  "Build long-term clients",
];

export type ProviderReview = { name: string; role: string; quote: string };

export const PROVIDER_REVIEWS: ProviderReview[] = [
  {
    name: "James R.",
    role: "Handyman",
    quote:
      "A great platform! I've been getting consistent tasks in my area and the payment process is easy.",
  },
  {
    name: "Sarah K.",
    role: "Cleaner",
    quote:
      "I love the flexibility. I can choose the tasks that fit my schedule and build my own client base.",
  },
  {
    name: "Daniel M.",
    role: "Mover",
    quote:
      "Taskora makes it simple to find real local jobs. The communication tools are also very helpful.",
  },
  {
    name: "Priya S.",
    role: "Gardener",
    quote:
      "Setting my own price and talking details before the job made every booking feel clear and fair.",
  },
  {
    name: "Tom W.",
    role: "Painter",
    quote:
      "Clients post exactly what they need, so I can bid with confidence and plan my week around real work.",
  },
  {
    name: "Aisha N.",
    role: "Cleaner",
    quote:
      "Getting paid securely through the platform means I can focus on doing a great job.",
  },
];

export const PROVIDER_CATEGORIES: { icon: LucideIcon; label: string }[] = [
  { icon: Hammer, label: "Handyman" },
  { icon: Sparkles, label: "Cleaning" },
  { icon: Truck, label: "Moving" },
  { icon: Sprout, label: "Gardening" },
  { icon: Brush, label: "Painting" },
  { icon: Armchair, label: "Assembly" },
  { icon: PawPrint, label: "Pet Care" },
  { icon: Ellipsis, label: "& More" },
];

export const PROVIDER_FAQ: FaqItem[] = [
  {
    question: "What type of tasks are available?",
    answer:
      "Providers can browse a wide range of local services, including home maintenance, cleaning, moving, gardening, creative work and more.",
  },
  {
    question: "How do I get paid?",
    answer:
      "Payments are processed securely through Taskora and released when the task is completed.",
  },
  {
    question: "Who will I be working with?",
    answer:
      "You will connect directly with service seekers who post tasks that fit your skills and service area.",
  },
  {
    question: "Is there insurance?",
    answer:
      "Taskora is built around secure payments, clear task details and a trusted community. Review the applicable protection information before accepting a task.",
  },
  {
    question: "Can I get task notifications?",
    answer:
      "Yes. Set up your profile and preferences to stay informed about tasks that match your services.",
  },
];
