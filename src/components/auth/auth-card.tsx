import { cn } from "cn";
import type { ReactNode } from "react";

type AuthCardProps = {
  children: ReactNode;
  className?: string;
};

export function AuthCard({ children, className }: AuthCardProps) {
  return (
    <div
      className={cn(
        "w-full max-w-125 rounded-3xl bg-background px-6 py-8 shadow-xl sm:px-10 sm:py-10",
        className,
      )}
    >
      {children}
    </div>
  );
}
