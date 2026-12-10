import { ChatDropdownModal } from "@/components/chat/chat-dropdown-modal";
import { Bell, Headset } from "lucide-react";
import { Link } from "react-router";

const ICON_BUTTON =
  "flex size-10 items-center justify-center rounded-full border border-transparent text-muted-foreground transition-colors duration-200 hover:border-primary/30 hover:bg-accent hover:text-primary focus-visible:border-primary focus-visible:ring-2 focus-visible:ring-ring/50 focus-visible:outline-none data-[state=open]:bg-accent data-[state=open]:text-primary";

export default function DashboardHeaderIcon() {
  return (
    <div className="flex items-center gap-2">
      <Link
        to=""
        aria-label="Notifications"
        title="Notifications"
        className={ICON_BUTTON}
      >
        <Bell className="size-5" />
      </Link>
      <ChatDropdownModal triggerClassName={ICON_BUTTON} />
      <Link to="" aria-label="Support" title="Support" className={ICON_BUTTON}>
        <Headset className="size-5" />
      </Link>
    </div>
  );
}
