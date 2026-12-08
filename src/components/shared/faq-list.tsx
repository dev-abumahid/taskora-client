import { cn } from "@/lib/utils";
import { Minus, Plus } from "lucide-react";
import { useState } from "react";

export type FaqItem = {
  question: string;
  answer: string;
};

type FaqListProps = {
  items: FaqItem[];
  /** Prefix for element ids, so two lists on one page don't clash. */
  idPrefix?: string;
  className?: string;
};

/** Accordion of questions; one open at a time, the first open by default. */
export function FaqList({ items, idPrefix = "faq", className }: FaqListProps) {
  const [openIndex, setOpenIndex] = useState<number | null>(0);

  return (
    <div className={cn("flex flex-col gap-3", className)}>
      {items.map((item, index) => {
        const isOpen = openIndex === index;
        const panelId = `${idPrefix}-panel-${index}`;
        const buttonId = `${idPrefix}-trigger-${index}`;

        return (
          <div
            key={item.question}
            className={cn(
              "rounded-[1.125rem] border shadow-sm transition-all duration-200",
              isOpen
                ? "border-brand-deep bg-linear-to-br from-brand-deep to-brand-deep-end shadow-md"
                : "border-border bg-card hover:border-primary/40",
            )}
          >
            <button
              id={buttonId}
              type="button"
              aria-expanded={isOpen}
              aria-controls={panelId}
              onClick={() => setOpenIndex(isOpen ? null : index)}
              className="flex w-full cursor-pointer items-center justify-between gap-3 px-4 py-3.5 text-left sm:px-6 sm:py-4.5"
            >
              <span
                className={cn(
                  "text-[0.9375rem] font-semibold tracking-tight sm:text-xl",
                  isOpen ? "text-brand-deep-foreground" : "text-foreground",
                )}
              >
                {item.question}
              </span>
              {isOpen ? (
                <Minus
                  aria-hidden
                  className="size-5.5 shrink-0 text-brand-highlight"
                />
              ) : (
                <Plus aria-hidden className="size-5.5 shrink-0 text-primary" />
              )}
            </button>

            {isOpen && (
              <div
                id={panelId}
                role="region"
                aria-labelledby={buttonId}
                className="px-4 pb-4 sm:px-6 sm:pb-5"
              >
                <p className="text-sm leading-relaxed text-brand-deep-muted sm:text-[0.9375rem]">
                  {item.answer}
                </p>
              </div>
            )}
          </div>
        );
      })}
    </div>
  );
}
