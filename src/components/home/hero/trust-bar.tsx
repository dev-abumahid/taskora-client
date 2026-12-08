import { CreditCard, MessageCircle, ShieldCheck, Star } from "lucide-react";

const TRUST_ITEMS = [
  {
    icon: ShieldCheck,
    label: "Verified Providers",
    description: "Trusted and background-checked",
  },
  {
    icon: Star,
    label: "Rated & Reviewed",
    description: "Real feedback from customers",
  },
  {
    icon: MessageCircle,
    label: "Secure Messaging",
    description: "Chat and manage your tasks safely",
  },
  {
    icon: CreditCard,
    label: "Safe Payment",
    description: "Secure and protected transactions",
  },
];

/** Deep-blue strip under the hero listing the platform's trust points. */
export function TrustBar() {
  return (
    <div className="bg-linear-to-r from-brand-deep to-brand-deep-end px-4 py-6 sm:px-6 lg:px-12 lg:py-7">
      <ul className="mx-auto grid max-w-300 grid-cols-1 gap-5 sm:grid-cols-2 lg:grid-cols-4 lg:gap-0 lg:divide-x lg:divide-brand-deep-foreground/20">
        {TRUST_ITEMS.map(({ icon: Icon, label, description }) => (
          <li
            key={label}
            className="flex items-center gap-4 lg:justify-center lg:px-4"
          >
            <span className="flex size-10.5 shrink-0 items-center justify-center rounded-full bg-card text-primary">
              <Icon className="size-5.5" aria-hidden />
            </span>
            <span className="flex min-w-0 flex-col gap-0.5">
              <span className="truncate text-sm font-bold text-brand-deep-foreground">
                {label}
              </span>
              <span className="truncate text-xs text-brand-deep-muted">
                {description}
              </span>
            </span>
          </li>
        ))}
      </ul>
    </div>
  );
}
