import type { ReactNode } from "react";

type AuthCardHeaderProps = {
  title: string;
  subtitle: ReactNode;
};

/** Logo mark, title and subtitle at the top of an auth card. */
export function AuthCardHeader({ title, subtitle }: AuthCardHeaderProps) {
  return (
    <div className="mb-6 text-center sm:mb-8">
      <img
        src="/logo_mini.png"
        alt=""
        aria-hidden
        className="mx-auto mb-3 size-16"
      />
      <h1 className="text-2xl font-bold text-foreground">{title}</h1>
      <p className="mt-1 text-sm">{subtitle}</p>
    </div>
  );
}
