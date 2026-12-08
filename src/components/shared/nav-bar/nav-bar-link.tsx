import { cn } from "@/lib/utils";
import { NavLink } from "react-router";

type NavBarLinkProps = Omit<
  React.ComponentProps<typeof NavLink>,
  "className" | "children"
> & {
  label: string;
  className?: string;
};

/** Text link that turns primary on hover and when its route is active. */
export function NavBarLink({ label, className, ...props }: NavBarLinkProps) {
  return (
    <NavLink
      {...props}
      className={({ isActive }) =>
        cn(
          "rounded-md px-1.5 py-2 text-sm font-semibold whitespace-nowrap transition-colors hover:text-primary focus-visible:ring-2 focus-visible:ring-ring/50 focus-visible:outline-none 2xl:px-2.5",
          isActive ? "text-primary" : "text-foreground",
          className,
        )
      }
    >
      {label}
    </NavLink>
  );
}
