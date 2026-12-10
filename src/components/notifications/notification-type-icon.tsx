import { cn } from "cn";
import { ClipboardList, CreditCard, MessageSquareText } from "lucide-react";

type NotificationTypeIconProps = {
  type: string;
  className?: string;
};

/** Chat / payment / task icon, picked from the notification type. */
export function NotificationTypeIcon({
  type,
  className,
}: NotificationTypeIconProps) {
  const value = type.toLowerCase();
  const isChat = value.includes("chat") || value.includes("message");
  const isPayment = value === "payment";
  const Icon = isChat
    ? MessageSquareText
    : isPayment
      ? CreditCard
      : ClipboardList;

  return (
    <span
      aria-hidden
      className={cn(
        "flex size-11 shrink-0 items-center justify-center rounded-full",
        isChat && "bg-accent text-primary",
        isPayment && "bg-success/10 text-success",
        !isChat && !isPayment && "bg-brand-orange/15 text-brand-orange",
        className,
      )}
    >
      <Icon className="size-[45%]" />
    </span>
  );
}
