import { PATHS } from "@/routes/paths";
import {
  ArrowLeftRight,
  CircleCheck,
  Inbox,
  Search,
  Send,
  Shield,
  ShieldHalf,
  Smartphone,
  SquarePen,
  UserCheck,
  Users,
  Wallet,
  Wrench,
  type LucideIcon,
} from "lucide-react";

export type Audience = "seeker" | "provider";

export type JourneyStep = {
  title: string;
  intro: string;
  outro: string;
  image: string;
  /** `contain` for UI screenshots that must not be cropped. Default `cover`. */
  imageFit?: "cover" | "contain";
  icon: LucideIcon;
};

const IMAGE_DIR = "/images/how-it-works";

export const JOURNEY_STEPS: Record<Audience, JourneyStep[]> = {
  seeker: [
    {
      title: "Post Your Service",
      intro:
        "Create a task with clear details, describe exactly what you need, and add important requirements so providers can understand your expectations.",
      outro: "Clear task details attract the right providers.",
      image: `${IMAGE_DIR}/seeker-post.webp`,
      icon: SquarePen,
    },
    {
      title: "Receive Bids from Providers",
      intro:
        "Once your task is posted, relevant providers can review your requirements, submit their bids, and share their pricing for your consideration.",
      outro: "Compare offers and find the best match for your needs.",
      image: `${IMAGE_DIR}/seeker-bids.webp`,
      imageFit: "contain",
      icon: Inbox,
    },
    {
      title: "Select the Right Provider",
      intro:
        "Compare incoming bids, review provider profiles, and choose the person who best matches your budget, preferred timeline, and expectations.",
      outro: "Choose confidently, with complete control.",
      image: `${IMAGE_DIR}/seeker-select.webp`,
      icon: UserCheck,
    },
    {
      title: "Make Secure Payment",
      intro:
        "Complete your payment securely through TASKORA, where your funds are safely held until the provider finishes the agreed service.",
      outro: "Your payment stays protected until the work is completed.",
      image: `${IMAGE_DIR}/seeker-payment.webp`,
      icon: ShieldHalf,
    },
    {
      title: "Get the Task Done",
      intro:
        "Your selected provider completes the service as agreed, while you can stay connected through TASKORA and share updates whenever needed.",
      outro: "Enjoy a smooth journey from bid to final result.",
      image: `${IMAGE_DIR}/seeker-done.webp`,
      icon: CircleCheck,
    },
  ],
  provider: [
    {
      title: "Browse Posted Tasks",
      intro:
        "Explore available tasks posted by seekers, filter opportunities that match your skills, and find jobs that suit your expertise.",
      outro: "Find tasks that match your skills and experience.",
      image: `${IMAGE_DIR}/provider-browse.webp`,
      icon: Search,
    },
    {
      title: "Submit Your Bid",
      intro:
        "Found a task that interests you? Send a competitive bid with your pricing, experience, and approach to show why you're the right fit.",
      outro: "A strong bid brings better opportunities your way.",
      image: `${IMAGE_DIR}/provider-bid.webp`,
      icon: Send,
    },
    {
      title: "Get Accepted by the Seeker",
      intro:
        "Once the seeker reviews your bid and selects you, you'll receive confirmation and can prepare to complete the requested task.",
      outro: "Get selected and move forward with confidence.",
      image: `${IMAGE_DIR}/provider-accepted.webp`,
      icon: UserCheck,
    },
    {
      title: "Complete the Task",
      intro:
        "Deliver quality work, follow the seeker's instructions, and maintain clear communication to ensure a smooth and successful experience.",
      outro: "Quality work creates trust and lasting opportunities.",
      image: `${IMAGE_DIR}/provider-complete.webp`,
      icon: Wrench,
    },
    {
      title: "Receive Your Payment",
      intro:
        "Once the seeker confirms completion, your payment is securely released to your registered account, rewarding your hard work.",
      outro: "Get rewarded for every successfully completed task.",
      image: `${IMAGE_DIR}/provider-paid.webp`,
      icon: Wallet,
    },
  ],
};

export const AUDIENCE_OPTIONS: {
  value: Audience;
  eyebrow: string;
  label: string;
  icon: LucideIcon;
}[] = [
  {
    value: "seeker",
    eyebrow: "I need a service",
    label: "For Service Seekers",
    icon: Users,
  },
  {
    value: "provider",
    eyebrow: "I want to earn",
    label: "For Service Providers",
    icon: Wrench,
  },
];

export const JOURNEY_BANNER: Record<
  Audience,
  {
    tag: string;
    title: string;
    description: string;
    checklist: string[];
    action: { label: string; to: string };
  }
> = {
  seeker: {
    tag: "Get help with confidence",
    title: "Your task, handled from start to finish",
    description:
      "Post what you need and let reliable local professionals come to you.",
    checklist: [
      "Compare provider bids",
      "Protected payments",
      "Trusted community",
    ],
    action: { label: "Post a Task", to: PATHS.postTask },
  },
  provider: {
    tag: "Grow your business",
    title: "Turn your skills into trusted work",
    description: "Find the right tasks and build your reputation.",
    checklist: [
      "Choose tasks that fit you",
      "Get paid securely",
      "Build your reputation",
    ],
    action: { label: "Join as a Provider", to: PATHS.becomeProvider },
  },
};

export const TRUST_POINTS: {
  icon: LucideIcon;
  title: string;
  description: string;
}[] = [
  {
    icon: Shield,
    title: "Safe & Secure",
    description: "Protected payments and secure transactions for all.",
  },
  {
    icon: ArrowLeftRight,
    title: "More Opportunities",
    description: "Compare bids or discover tasks that match your skills.",
  },
  {
    icon: Users,
    title: "Trusted Community",
    description: "Connect with reliable people and build your reputation.",
  },
  {
    icon: Smartphone,
    title: "Smart Management",
    description: "Post, bid, track and manage tasks on the go.",
  },
];
