import { Flag, Lock, MessageSquareText, type LucideIcon } from "lucide-react";
import { HelpIcon } from "./help-icon";

const TOPICS: { icon: LucideIcon; title: string; description: string }[] = [
  {
    icon: Lock,
    title: "Secure by design",
    description: "Safe payment handling and private account information.",
  },
  {
    icon: MessageSquareText,
    title: "Clear communication",
    description: "Transparent reviews and organised conversations.",
  },
  {
    icon: Flag,
    title: "Quick resolution",
    description: "Simple ways to report concerns and request help.",
  },
];

export function HelpTopicGrid() {
  return (
    <ul className="grid gap-4 sm:grid-cols-2 lg:grid-cols-[repeat(3,15.625rem)]">
      {TOPICS.map(({ icon, title, description }) => (
        <li
          key={title}
          className="flex flex-col gap-2 rounded-xl border bg-card p-4 shadow-lg shadow-primary/5"
        >
          <HelpIcon icon={icon} />
          <h3 className="mt-1 text-lg font-extrabold text-foreground">
            {title}
          </h3>
          <p className="text-sm leading-normal text-muted-foreground">
            {description}
          </p>
        </li>
      ))}
    </ul>
  );
}
