import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { cn } from "@/lib/utils";
import type { T_referral_program } from "@/types/admin-referral";
import { LoaderCircle, Search } from "lucide-react";
import { useController, useFormContext, useWatch } from "react-hook-form";
import { AdjustableUserCard } from "./adjustable-user-card";
import { useAdjustableUsers } from "./use-adjustable-users";
import {
  walletTypeOf,
  type WalletFormValues,
} from "./wallet-adjustment-values";

const ROLES: { role: T_referral_program; title: string }[] = [
  { role: "provider", title: "Provider Wallet" },
  { role: "seeker", title: "Seeker Wallet" },
];

/** Provider / seeker switch, user search and the chosen recipient. */
export function RecipientPicker() {
  const { control, register, setValue } = useFormContext<WalletFormValues>();
  const [role, search] = useWatch({ control, name: ["role", "search"] });
  const {
    field: { value: user, onChange: setUser },
    fieldState: { error },
  } = useController({
    control,
    name: "user",
    rules: {
      validate: (value) =>
        value !== null || "Please select a recipient user before submitting.",
    },
  });
  const results = useAdjustableUsers(role, search, user !== null);

  const switchRole = (next: T_referral_program) => {
    if (next === role && !user) return;
    setValue("role", next);
    setValue("search", "");
    setUser(null);
  };

  return (
    <div className="space-y-3">
      <div className="grid grid-cols-2 gap-2" role="group" aria-label="Wallet">
        {ROLES.map((option) => {
          const active = option.role === role;
          return (
            <button
              key={option.role}
              type="button"
              aria-pressed={active}
              onClick={() => switchRole(option.role)}
              className={cn(
                "rounded-lg border p-3 text-left transition-colors hover:bg-muted/50 focus-visible:ring-3 focus-visible:ring-ring/50 focus-visible:outline-none",
                active && "border-primary bg-primary/5",
              )}
            >
              <span
                className={cn(
                  "block text-sm font-semibold",
                  active ? "text-primary" : "text-foreground",
                )}
              >
                {option.title}
              </span>
              <span className="font-mono text-xs text-muted-foreground">
                {walletTypeOf(option.role)}
              </span>
            </button>
          );
        })}
      </div>

      {user ? (
        <AdjustableUserCard user={user} onChange={() => setUser(null)} />
      ) : (
        <div className="space-y-2">
          <div className="relative">
            <Search
              className="pointer-events-none absolute top-1/2 left-3 size-4 -translate-y-1/2 text-muted-foreground"
              aria-hidden
            />
            <Input
              type="search"
              className="pl-9"
              aria-label={`Search ${role}s`}
              placeholder={
                role === "provider"
                  ? "Search provider by name, category, email..."
                  : "Search seeker by name, email..."
              }
              aria-invalid={Boolean(error)}
              {...register("search")}
            />
            {results.isFetching && (
              <LoaderCircle
                className="absolute top-1/2 right-3 size-4 -translate-y-1/2 animate-spin text-muted-foreground"
                aria-hidden
              />
            )}
          </div>

          <div className="max-h-56 overflow-y-auto rounded-lg border">
            {results.isError ? (
              <div className="flex flex-col items-center gap-2 p-4 text-center text-sm text-destructive">
                Could not load {role}s. Please try again.
                <Button
                  type="button"
                  variant="outline"
                  size="sm"
                  onClick={() => void results.refetch()}
                >
                  Retry
                </Button>
              </div>
            ) : results.users.length === 0 ? (
              <p className="p-4 text-center text-sm text-muted-foreground">
                {results.isFetching
                  ? "Searching..."
                  : results.term
                    ? `No ${role}s matching "${results.term}"`
                    : `No ${role}s found.`}
              </p>
            ) : (
              <ul className="divide-y">
                {results.users.map((option) => (
                  <li key={option.id}>
                    <button
                      type="button"
                      onClick={() => setUser(option)}
                      className="flex w-full flex-col px-3 py-2 text-left hover:bg-muted/60 focus-visible:bg-muted/60 focus-visible:outline-none"
                    >
                      <span className="truncate text-sm font-medium text-foreground">
                        {option.name}
                      </span>
                      <span className="truncate text-xs text-muted-foreground">
                        {option.subtitle}
                      </span>
                    </button>
                  </li>
                ))}
              </ul>
            )}
          </div>
        </div>
      )}

      {error && (
        <p role="alert" className="text-xs text-destructive">
          {error.message}
        </p>
      )}
    </div>
  );
}
