import { Avatar, AvatarFallback, AvatarImage } from "@/components/ui/avatar";
import { cn } from "cn";
import { initials } from "./chat-format";

type ChatAvatarProps = {
  name: string;
  url?: string;
  className?: string;
};

export function ChatAvatar({ name, url, className }: ChatAvatarProps) {
  return (
    <Avatar className={cn("size-10 shrink-0", className)}>
      {url && <AvatarImage src={url} alt="" />}
      <AvatarFallback className="bg-accent text-sm font-semibold text-primary">
        {initials(name)}
      </AvatarFallback>
    </Avatar>
  );
}
