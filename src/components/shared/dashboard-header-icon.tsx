import { Bell, Headset, Mail } from "lucide-react";
import { Link } from "react-router";

const headerIcons = [
  { label: "Notifications", to: "", icon: Bell },
  { label: "Messages", to: "", icon: Mail },
  { label: "Support", to: "", icon: Headset },
];

export default function DashboardHeaderIcon() {
  return (
    <div className="flex items-center gap-2">
      {headerIcons.map(({ label, to, icon: Icon }) => (
        <Link
          key={label}
          to={to}
          aria-label={label}
          title={label}
          className="flex size-10 items-center justify-center rounded-full border border-transparent text-muted-foreground transition-colors duration-200 hover:border-primary/30 hover:bg-accent hover:text-primary focus-visible:border-primary focus-visible:ring-2 focus-visible:ring-ring/50 focus-visible:outline-none"
        >
          <Icon className="size-5" />
        </Link>
      ))}
    </div>
  );
}
