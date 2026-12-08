import { cn } from "@/lib/utils";
import {
  Bell,
  BatteryFull,
  CalendarCheck,
  ChevronRight,
  CircleCheck,
  Hammer,
  House,
  ListChecks,
  MessageCircle,
  Search,
  Signal,
  User,
  Users,
  Wifi,
  type LucideIcon,
} from "lucide-react";

const ITEMS: { icon: LucideIcon; title: string; subtitle: string }[] = [
  { icon: Search, title: "Post a Task", subtitle: "Describe what you need" },
  {
    icon: Users,
    title: "Find a Provider",
    subtitle: "Compare bids, pick the best",
  },
  { icon: CircleCheck, title: "Get It Done", subtitle: "Completed as agreed" },
];

const NAV_ICONS = [House, ListChecks, MessageCircle, User];

function FloatingIcon({
  icon: Icon,
  className,
}: {
  icon: LucideIcon;
  className: string;
}) {
  return (
    <span
      className={cn(
        "absolute z-10 flex size-14.5 items-center justify-center rounded-[1.05rem] bg-card text-primary shadow-xl shadow-foreground/15 lg:size-19 lg:rounded-[1.375rem]",
        className,
      )}
    >
      <Icon className="size-6 lg:size-8" />
    </span>
  );
}

/** Illustrated Taskora app screen with floating service icons (decorative). */
export function PhoneMockup() {
  return (
    <div
      aria-hidden
      className="relative mx-auto h-106 w-full max-w-90 lg:h-104"
    >
      <FloatingIcon icon={House} className="top-37.5 left-0" />
      <FloatingIcon icon={Hammer} className="top-5 right-0" />
      <FloatingIcon
        icon={CalendarCheck}
        className="top-57.5 right-0 lg:-right-1.5"
      />

      <div className="absolute top-0 left-1/2 flex h-102.5 w-56 -translate-x-1/2 flex-col overflow-hidden rounded-[2.25rem] border-6 border-primary bg-background shadow-2xl shadow-primary/25 lg:h-102 lg:w-59">
        <span className="mx-auto h-4.5 w-17.5 shrink-0 rounded-b-[0.875rem] bg-primary" />
        <div className="flex items-center justify-between px-4 pt-1 text-[0.625rem] font-bold text-foreground">
          9:41
          <span className="flex gap-1">
            <Signal className="size-2.5" />
            <Wifi className="size-2.5" />
            <BatteryFull className="size-2.5" />
          </span>
        </div>
        <div className="flex items-center justify-between px-4 pt-3">
          <span className="text-[1.375rem] font-extrabold text-primary">
            taskora
          </span>
          <span className="flex size-7 items-center justify-center rounded-full bg-card shadow-md">
            <Bell className="size-3.5 text-foreground" />
          </span>
        </div>
        <div className="px-4 pt-2.5">
          <p className="text-[0.7rem] text-muted-foreground">Welcome back</p>
          <p className="text-sm font-bold text-foreground">
            What do you need today?
          </p>
        </div>

        {ITEMS.map(({ icon: Icon, title, subtitle }) => (
          <div
            key={title}
            className="mx-3.5 mt-2 flex items-center gap-2.5 rounded-xl bg-card px-2.5 py-2 shadow-md shadow-foreground/5"
          >
            <span className="flex size-7.5 shrink-0 items-center justify-center rounded-lg bg-accent text-primary">
              <Icon className="size-3.5" />
            </span>
            <span className="flex flex-1 flex-col">
              <span className="text-xs leading-tight font-bold text-foreground">
                {title}
              </span>
              <span className="text-[0.6rem] text-muted-foreground">
                {subtitle}
              </span>
            </span>
            <ChevronRight className="size-3.5 text-muted-foreground" />
          </div>
        ))}

        <div className="mx-3.5 mt-2.5 rounded-xl bg-linear-to-br from-brand-deep to-brand-deep-end p-3 text-brand-deep-foreground">
          <div className="flex items-center justify-between">
            <span className="text-[0.72rem] font-bold">Home cleaning</span>
            <span className="rounded-full bg-brand-deep-foreground/15 px-2 py-0.5 text-[0.56rem]">
              In progress
            </span>
          </div>
          <div className="mt-2 h-1.25 overflow-hidden rounded-full bg-brand-deep-foreground/20">
            <div className="h-full w-[70%] rounded-full bg-brand-highlight" />
          </div>
        </div>

        <div className="mt-auto flex justify-around border-t bg-card py-2.5">
          {NAV_ICONS.map((Icon, index) => (
            <Icon
              key={index}
              className={cn(
                "size-4",
                index === 0 ? "text-primary" : "text-muted-foreground/60",
              )}
            />
          ))}
        </div>
      </div>
    </div>
  );
}
