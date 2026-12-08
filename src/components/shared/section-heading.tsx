import { cn } from "@/lib/utils";
import type { ReactNode } from "react";

type SectionHeadingProps = {
  eyebrow: string;
  /** Plain part of the title. */
  title: string;
  /** Part of the title rendered in the highlight color, after `title`. */
  highlight?: string;
  /** Text after the highlight, e.g. "Tips, Stories" + " and More". */
  titleSuffix?: string;
  description?: ReactNode;
  align?: "left" | "center";
  /** `inverse` is for dark brand backgrounds. */
  tone?: "default" | "inverse";
  as?: "h1" | "h2";
  className?: string;
};

export function SectionHeading({
  eyebrow,
  title,
  highlight,
  titleSuffix,
  description,
  align = "left",
  tone = "default",
  as: Heading = "h2",
  className,
}: SectionHeadingProps) {
  const inverse = tone === "inverse";

  return (
    <div
      className={cn(
        "flex flex-col gap-3",
        align === "center" && "items-center text-center",
        className,
      )}
    >
      <p
        className={cn(
          "text-xs font-extrabold tracking-[0.17em] uppercase sm:text-sm",
          inverse ? "text-brand-deep-foreground" : "text-primary",
        )}
      >
        {eyebrow}
      </p>
      <Heading
        className={cn(
          "text-3xl leading-tight font-bold tracking-tight text-balance sm:text-4xl lg:text-[2.5rem]",
          inverse ? "text-brand-deep-foreground" : "text-foreground",
        )}
      >
        {title}
        {highlight && (
          <span className={inverse ? "text-brand-highlight" : "text-primary"}>
            {highlight}
          </span>
        )}
        {titleSuffix}
      </Heading>
      {description && (
        <p
          className={cn(
            "max-w-2xl text-base leading-relaxed sm:text-lg",
            inverse ? "text-brand-deep-muted" : "text-muted-foreground",
          )}
        >
          {description}
        </p>
      )}
    </div>
  );
}
