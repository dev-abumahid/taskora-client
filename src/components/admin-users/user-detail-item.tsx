import type { ReactNode } from "react";

/** Labelled tile in an admin user detail dialog; use inside a `<dl>`. */
export function UserDetailItem({
  label,
  children,
}: {
  label: string;
  children: ReactNode;
}) {
  return (
    <div className="rounded-lg bg-muted/50 p-4">
      <dt className="text-sm text-muted-foreground">{label}</dt>
      <dd className="mt-2 text-base font-medium text-foreground">{children}</dd>
    </div>
  );
}
