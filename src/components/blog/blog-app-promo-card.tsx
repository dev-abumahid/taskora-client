import { CircleCheck } from "lucide-react";

const FEATURES = [
  "Post & manage tasks",
  "Get real-time updates",
  "Message providers",
];

const STORES = [
  { small: "Download on the", name: "App Store" },
  { small: "GET IT ON", name: "Google Play" },
];

/** Sidebar "Get More Done with the Taskora App" card. */
export function BlogAppPromoCard() {
  return (
    <aside
      aria-labelledby="blog-app-title"
      className="overflow-hidden rounded-[1.375rem] bg-linear-to-br from-brand-deep to-brand-deep-end px-6 pt-7 text-brand-deep-foreground shadow-xl shadow-brand-deep/20"
    >
      <h2 id="blog-app-title" className="text-2xl leading-tight font-bold">
        Get More Done with the <br />
        <span className="text-brand-highlight">Taskora App</span>
      </h2>

      <ul className="mt-4.5 flex flex-col gap-2.5">
        {FEATURES.map((feature) => (
          <li
            key={feature}
            className="flex items-center gap-2.5 text-brand-deep-muted"
          >
            <CircleCheck
              className="size-5 shrink-0 text-brand-highlight"
              aria-hidden
            />
            {feature}
          </li>
        ))}
      </ul>

      <div className="mt-5 grid grid-cols-2 gap-2.5">
        {STORES.map((store) => (
          <span
            key={store.name}
            aria-label={`${store.name} (coming soon)`}
            className="flex flex-col rounded-[0.625rem] border border-brand-deep-foreground/25 bg-foreground/25 px-2.5 py-1.5 leading-tight dark:bg-background/30"
          >
            <span className="text-[0.6rem] text-brand-deep-muted">
              {store.small}
            </span>
            <span className="text-sm font-bold">{store.name}</span>
          </span>
        ))}
      </div>

      <img
        src="/images/blog/app-phone.webp"
        alt=""
        loading="lazy"
        className="mx-auto mt-4 h-60 w-auto object-contain object-bottom"
      />
    </aside>
  );
}
