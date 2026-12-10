import { ChatDropdownModal } from "@/components/chat/chat-dropdown-modal";
import { CreateSupportTicketModal } from "@/components/help-center/create-support-ticket-modal";
import { NotificationDropdownModal } from "@/components/notifications/notification-dropdown-modal";

const ICON_BUTTON =
  "flex size-10 items-center justify-center rounded-full border border-transparent text-muted-foreground transition-colors duration-200 hover:border-primary/30 hover:bg-accent hover:text-primary focus-visible:border-primary focus-visible:ring-2 focus-visible:ring-ring/50 focus-visible:outline-none data-[state=open]:bg-accent data-[state=open]:text-primary";

export default function DashboardHeaderIcon() {
  return (
    <div className="flex items-center gap-2">
      <NotificationDropdownModal triggerClassName={ICON_BUTTON} />
      <ChatDropdownModal triggerClassName={ICON_BUTTON} />
      <CreateSupportTicketModal triggerClassName={ICON_BUTTON} />
    </div>
  );
}
