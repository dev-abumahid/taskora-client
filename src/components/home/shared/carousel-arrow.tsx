import { cn } from "@/lib/utils";
import { ChevronLeft, ChevronRight } from "lucide-react";

type CarouselArrowProps = {
  direction: "previous" | "next";
  visible: boolean;
  onClick: () => void;
};

/** Round previous/next button that sits on the edges of a carousel track. */
export function CarouselArrow({
  direction,
  visible,
  onClick,
}: CarouselArrowProps) {
  const Icon = direction === "previous" ? ChevronLeft : ChevronRight;

  return (
    <button
      type="button"
      onClick={onClick}
      aria-label={direction === "previous" ? "Previous" : "Next"}
      tabIndex={visible ? 0 : -1}
      aria-hidden={!visible}
      className={cn(
        "absolute top-1/2 z-10 flex size-10 -translate-y-1/2 items-center justify-center rounded-full border bg-card text-foreground shadow-md transition-all duration-200 hover:bg-primary hover:text-primary-foreground hover:shadow-lg hover:shadow-primary/30 focus-visible:ring-2 focus-visible:ring-ring/50 focus-visible:outline-none",
        direction === "previous" ? "left-1 lg:-left-5" : "right-1 lg:-right-5",
        visible ? "opacity-100" : "pointer-events-none opacity-0",
      )}
    >
      <Icon className="size-6" />
    </button>
  );
}
