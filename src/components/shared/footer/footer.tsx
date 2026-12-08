import { COMPANY_ABN, FOOTER_COLUMNS } from "./footer-data";
import { FooterBrand } from "./footer-brand";
import { FooterLinkColumn } from "./footer-link-column";

/** Public site footer, ported from old_flutter/lib/shared/widgets/web_footer.dart. */
export function Footer() {
  return (
    <footer className="bg-footer text-footer-foreground">
      <div className="mx-auto grid max-w-300 gap-10 px-4 py-12 sm:grid-cols-2 sm:px-6 lg:grid-cols-[2fr_1fr_1fr_1fr] lg:px-12 lg:py-16 xl:px-0">
        <FooterBrand />
        {FOOTER_COLUMNS.map((column) => (
          <FooterLinkColumn key={column.title} {...column} />
        ))}
      </div>
      <div className="border-t border-footer-foreground/40 px-4 py-5 text-center text-xs text-footer-foreground/80">
        © {new Date().getFullYear()} TASKORA. All rights reserved. ABN{" "}
        <span className="underline">{COMPANY_ABN}</span>
      </div>
    </footer>
  );
}
