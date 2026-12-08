import { CircleCheck, Gavel, UserCheck, Wallet } from "lucide-react";
import { HeroFloatingBadge } from "./hero-floating-badge";

/** Decorative hero art: photo on a soft blob with floating status badges. */
export function HeroVisual() {
  return (
    <div
      aria-hidden
      className="relative mx-auto h-82.5 w-full max-w-130 lg:h-100"
    >
      <div className="absolute inset-x-9 top-14 bottom-2 -rotate-2 rounded-[198px_215px_178px_235px] bg-primary/12 lg:top-21.5 lg:right-10 lg:bottom-0 lg:left-20" />
      <div className="absolute inset-x-15 top-0 bottom-2.5 overflow-hidden rounded-t-full lg:right-16 lg:bottom-0 lg:left-25">
        <img
          src="/images/how-it-works/hero-woman-phone.webp"
          alt=""
          className="size-full object-contain object-bottom"
        />
      </div>

      <HeroFloatingBadge
        icon={Gavel}
        text="You've got a new bid!"
        className="top-7.5 left-0 -rotate-3 lg:top-11"
      />
      <HeroFloatingBadge
        icon={UserCheck}
        text="You've been selected!"
        className="top-24 right-0 rotate-3 lg:top-29.5 lg:-right-5"
      />
      <div className="absolute top-49 left-0 flex -rotate-3 items-center gap-2 rounded-xl bg-card/95 px-3 py-2 shadow-xl shadow-primary/15 lg:top-59 lg:-left-2.5 lg:gap-2.5 lg:rounded-2xl lg:px-5 lg:py-3.5">
        <CircleCheck className="size-5 fill-primary text-card lg:size-7" />
        <span className="text-xs font-bold text-foreground lg:text-base">
          Task Completed!
        </span>
      </div>
      <HeroFloatingBadge
        icon={Wallet}
        text="You've been paid!"
        tone="success"
        className="top-65.5 right-0 -rotate-3 lg:top-74 lg:-right-2.5"
      />
    </div>
  );
}
