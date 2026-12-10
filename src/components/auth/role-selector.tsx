import type { T_user_role } from "@/types/auth";
import { cn } from "cn";

export type SignupRole = Exclude<T_user_role, "admin">;

const ROLES: { value: SignupRole; label: string }[] = [
  { value: "seeker", label: "Seeker" },
  { value: "provider", label: "Provider" },
];

type RoleSelectorProps = {
  value: SignupRole;
  onChange: (role: SignupRole) => void;
};

/** Seeker / Provider switch on the sign-up form. */
export function RoleSelector({ value, onChange }: RoleSelectorProps) {
  return (
    <div
      role="radiogroup"
      aria-label="Account type"
      className="grid grid-cols-2 gap-1 rounded-xl bg-primary p-1 shadow-md shadow-primary/20 w-3xs mx-auto" 
    >
      {ROLES.map((role) => {
        const selected = role.value === value;
        return (
          <button
            key={role.value}
            type="button"
            role="radio"
            aria-checked={selected}
            onClick={() => onChange(role.value)}
            className={cn(
              "h-10 rounded-xl font-heading text-sm font-semibold transition-colors focus-visible:ring-2 focus-visible:ring-primary-foreground focus-visible:outline-none",
              selected
                ? "bg-background text-primary shadow-sm"
                : "text-primary-foreground hover:bg-primary-foreground/10",
            )}
          >
            {role.label}
          </button>
        );
      })}
    </div>
  );
}
