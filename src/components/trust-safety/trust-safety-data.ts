import type { PolicySectionData } from "@/components/shared/policy-section";
import {
  Headset,
  Lock,
  MessageSquareText,
  ShieldCheck,
  type LucideIcon,
} from "lucide-react";

export const SAFETY_PILLARS: {
  icon: LucideIcon;
  title: string;
  description: string;
}[] = [
  {
    icon: ShieldCheck,
    title: "Verified Professionals",
    description:
      "All service providers must complete identity verification and eligibility checks before joining the platform.",
  },
  {
    icon: Lock,
    title: "Secure Payments",
    description:
      "All transactions are handled through encrypted payment system. Your financial information is always protected.",
  },
  {
    icon: MessageSquareText,
    title: "Community Reviews",
    description:
      "Transparent ratings and detailed reviews help you make informed decisions with confidence and peace of mind.",
  },
  {
    icon: Headset,
    title: "Dedicated Support Team",
    description:
      "Our Australian-based safety team monitors activity and responds quickly to reports or suspicious behaviour.",
  },
];

export const SAFETY_INTRO: PolicySectionData = {
  title: "How We Keep Our Community Safe",
  blocks: [
    "We continuously invest in tools, technology, and human review processes to ensure the highest standards of safety. Our commitment includes identity verification, secure payments, transparent reviews, dispute resolution, and proactive fraud detection.",
  ],
};

export const SAFETY_SECTIONS: PolicySectionData[] = [
  {
    title: "Verified Identities for Real Accountability",
    blocks: [
      "To protect both customers and service providers, we require valid Australian identification and may request additional verification steps when necessary. Verification helps reduce fraud and ensures that real, qualified people are offering services.",
      {
        heading: "Verification Methods We Use:",
        items: [
          "Government-issued ID checks",
          "Biometric or selfie match",
          "ABN/ACN validation (where applicable)",
          "Right-to-work confirmation (for providers offering professional services)",
        ],
      },
    ],
  },
  {
    title: "Safe, Transparent, and Traceable Transactions",
    blocks: [
      "We never release payment until a job is completed. All payments processed through our platform are encrypted and monitored for unusual activity.",
      {
        heading: "We protect you with:",
        items: [
          "PCI-compliant payment processors",
          "Instant activity alerts",
          "Built-in fraud protection",
          "Automatic records for every job",
        ],
      },
    ],
  },
  {
    title: "Our Marketplace Rules",
    blocks: [
      "To keep our community safe and respectful, all members must follow our Community Standards:",
      {
        heading: "You must:",
        items: [
          "Provide accurate information",
          "Communicate respectfully",
          "Arrive on time and perform services as agreed",
          "Maintain professionalism at all times",
          "Respect property and privacy",
          "Follow Australian laws and licenses related to your service",
        ],
      },
      {
        heading: "Strictly prohibited:",
        items: [
          "Harassment or discrimination",
          "Fraud, impersonation, or misleading behaviour",
          "Unsafe or illegal services",
          "Off-platform payments",
          "Abuse of the review system",
        ],
      },
    ],
  },
  {
    title: "Your Privacy Is Always Protected",
    blocks: [
      "We follow Australia’s Privacy Act 1988 (Cth) and apply strong data protection practices to safeguard your personal information.",
      "We never share your data with providers until a booking is confirmed. Your information is encrypted and stored securely according to Australian privacy requirements.",
    ],
  },
];
