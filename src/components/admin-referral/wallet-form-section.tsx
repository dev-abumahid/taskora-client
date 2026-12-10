import type { ReactNode } from "react";

type WalletFormSectionProps = {
  title: string;
  description: string;
  children: ReactNode;
};

/** Numbered step of the wallet adjustment form. */
export function WalletFormSection({
  title,
  description,
  children,
}: WalletFormSectionProps) {
  return (
    <section className="space-y-3">
      <div>
        <h3 className="text-xs font-bold tracking-wide text-foreground uppercase">
          {title}
        </h3>
        <p className="text-xs text-muted-foreground">{description}</p>
      </div>
      {children}
    </section>
  );
}
