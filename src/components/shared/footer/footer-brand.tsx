import { PATHS } from "@/routes/paths";
import { Apple, Smartphone } from "lucide-react";
import { Link } from "react-router";
import { SOCIAL_LINKS } from "./footer-data";

const iconCircleClass =
  "flex size-9 items-center justify-center rounded-full bg-footer-foreground/90 transition-transform";

/** Logo, tagline, social links and the (coming soon) app store badges. */
export function FooterBrand() {
  return (
    <div className="flex flex-col gap-5">
      <Link to={PATHS.home} aria-label="Taskora home" className="self-start">
        <img
          src="/logo.svg"
          alt="Taskora"
          className="h-9 w-auto brightness-0 invert"
        />
      </Link>
      <p className="max-w-xs text-sm leading-relaxed text-footer-foreground/75">
        Australia's trusted marketplace for getting things done. Post a task,
        get bids, and hire with confidence.
      </p>

      <ul className="flex flex-wrap gap-3" aria-label="Social media">
        {SOCIAL_LINKS.map((social) => (
          <li key={social.label}>
            {social.href ? (
              <a
                href={social.href}
                target="_blank"
                rel="noopener noreferrer"
                aria-label={social.label}
                title={social.label}
                className={`${iconCircleClass} hover:-translate-y-0.5 focus-visible:ring-2 focus-visible:ring-ring/50 focus-visible:outline-none`}
              >
                <img src={social.icon} alt="" className="size-5" />
              </a>
            ) : (
              <span
                aria-label={social.label}
                title={social.label}
                className={`${iconCircleClass} opacity-60`}
              >
                <img src={social.icon} alt="" className="size-5" />
              </span>
            )}
          </li>
        ))}
      </ul>

      <div className="flex flex-wrap gap-3">
        {[
          { icon: Apple, label: "App Store" },
          { icon: Smartphone, label: "Play Store" },
        ].map(({ icon: Icon, label }) => (
          <span
            key={label}
            title={`${label}: Coming Soon!`}
            className="flex items-center gap-2 rounded-lg border border-footer-foreground/30 px-3 py-2 text-xs text-footer-foreground"
          >
            <Icon className="size-5" aria-hidden />
            {label}
            <span className="sr-only">(coming soon)</span>
          </span>
        ))}
      </div>
    </div>
  );
}
