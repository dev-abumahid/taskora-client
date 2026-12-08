import { Link } from "react-router";
import type { FooterLink } from "./footer-data";

type FooterLinkColumnProps = {
  title: string;
  links: FooterLink[];
};

export function FooterLinkColumn({ title, links }: FooterLinkColumnProps) {
  return (
    <nav aria-label={title} className="flex flex-col gap-4">
      <h2 className="text-base font-bold text-footer-foreground">{title}</h2>
      <ul className="flex flex-col gap-3">
        {links.map((link) => (
          <li key={link.to}>
            <Link
              to={link.to}
              className="text-sm text-footer-foreground/75 transition-colors hover:text-footer-foreground hover:underline focus-visible:ring-2 focus-visible:ring-ring/50 focus-visible:outline-none"
            >
              {link.label}
            </Link>
          </li>
        ))}
      </ul>
    </nav>
  );
}
