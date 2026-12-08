import { SAFETY_PILLARS } from "./trust-safety-data";

/** Four highlight cards: verification, payments, reviews, support. */
export function SafetyPillars() {
  return (
    <ul className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
      {SAFETY_PILLARS.map(({ icon: Icon, title, description }) => (
        <li
          key={title}
          className="flex flex-col gap-2 rounded-xl border bg-card p-6 shadow-sm"
        >
          <Icon className="mb-2 size-7 text-primary" aria-hidden />
          <h3 className="text-lg font-bold text-foreground">{title}</h3>
          <p className="text-sm leading-normal text-muted-foreground">
            {description}
          </p>
        </li>
      ))}
    </ul>
  );
}
