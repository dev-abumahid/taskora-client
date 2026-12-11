import { ChatDropdownModal } from "@/components/chat/chat-dropdown-modal";
import { CreateSupportTicketModal } from "@/components/help-center/create-support-ticket-modal";
import { NotificationDropdownModal } from "@/components/notifications/notification-dropdown-modal";
import { useAppSelector } from "@/redux/hooks";
import { PATHS } from "@/routes/paths";
import { Mail } from "lucide-react";
import { Link } from "react-router";

const ICON_BUTTON =
  "flex size-10 items-center justify-center rounded-full border border-transparent text-muted-foreground transition-colors duration-200 hover:border-primary/30 hover:bg-accent hover:text-primary focus-visible:border-primary focus-visible:ring-2 focus-visible:ring-ring/50 focus-visible:outline-none data-[state=open]:bg-accent data-[state=open]:text-primary";

export default function DashboardHeaderIcon() {
  const role = useAppSelector((state) => state.auth.role);

  return (
    <div className="flex items-center gap-2">
      <NotificationDropdownModal triggerClassName={ICON_BUTTON} />
      {/* Admins have no direct chats: their inbox is the admin Messages page. */}
      {role === "admin" ? (
        <Link
          to={PATHS.adminMessages}
          aria-label="Messages"
          title="Messages"
          className={ICON_BUTTON}
        >
          <Mail className="size-5" />
        </Link>
      ) : (
        <ChatDropdownModal triggerClassName={ICON_BUTTON} />
      )}
      <CreateSupportTicketModal triggerClassName={ICON_BUTTON} />
    </div>
  );
}
