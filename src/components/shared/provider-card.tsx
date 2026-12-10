import { ChatAvatar } from "@/components/chat/chat-avatar";
import { StarRating } from "@/components/shared/star-rating";
import { Button } from "@/components/ui/button";
import { MapPin } from "lucide-react";
import type { ReactNode } from "react";
import { Link } from "react-router";

type ProviderCardProps = {
  name: string;
  /** The provider's main category. */
  trade: string;
  rating: number;
  location: string;
  /** e.g. "$45 / hr" or "N/A". */
  rate: string;
  /** Percentage, 0–100. */
  jobSuccess: number;
  avatarUrl?: string;
  profileTo: string;
  /** Shown in the top-right corner, e.g. a favourite toggle. */
  action?: ReactNode;
};

/** A provider at a glance with "View Profile" (ProviderCard in Flutter). */
export function ProviderCard({
  name,
  trade,
  rating,
  location,
  rate,
  jobSuccess,
  avatarUrl,
  profileTo,
  action,
}: ProviderCardProps) {
  const stats = [
    { label: "Location", value: location || "N/A", icon: true },
    { label: "Rate", value: rate, icon: false },
    { label: "Job Success", value: `${jobSuccess}%`, icon: false },
  ];

  return (
    <article className="flex h-full flex-col overflow-hidden rounded-xl border bg-card shadow-xs transition-[border-color,box-shadow] hover:border-primary hover:shadow-md">
      <div className="relative flex flex-col items-center gap-1 px-4 pt-6 pb-5 text-center">
        {action && <div className="absolute top-3 right-3">{action}</div>}
        <ChatAvatar name={name} url={avatarUrl} className="mb-2 size-18" />
        <h3 className="w-full truncate font-semibold text-foreground">
          {name}
        </h3>
        <p
          className="w-full truncate text-sm text-muted-foreground"
          title={trade}
        >
          {trade}
        </p>
        <div className="mt-1 flex items-center gap-1.5">
          <span className="rounded bg-primary px-1.5 py-0.5 text-[11px] font-bold text-primary-foreground">
            {rating.toFixed(1)}
          </span>
          <StarRating rating={rating} />
        </div>
      </div>

      <div className="mt-auto flex flex-col gap-4 bg-accent/50 p-4">
        <dl className="grid grid-cols-3 gap-2">
          {stats.map((stat) => (
            <div key={stat.label} className="flex min-w-0 flex-col gap-0.5">
              <dt className="truncate text-xs text-muted-foreground">
                {stat.label}
              </dt>
              <dd className="flex min-w-0 items-center gap-1 text-[13px] font-semibold text-foreground">
                {stat.icon && (
                  <MapPin className="size-3.5 shrink-0" aria-hidden />
                )}
                <span className="truncate" title={stat.value}>
                  {stat.value}
                </span>
              </dd>
            </div>
          ))}
        </dl>
        <Button asChild className="h-11 w-full">
          <Link to={profileTo}>View Profile</Link>
        </Button>
      </div>
    </article>
  );
}
