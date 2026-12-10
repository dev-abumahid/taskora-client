import { Clock } from "lucide-react";
import type { ReactNode } from "react";

type NoticeBoxProps = {
  title?: string;
  children: ReactNode;
};

/** Orange notice with a clock icon, used for cancellation terms. */
export function NoticeBox({ title, children }: NoticeBoxProps) {
  return (
    <div className="flex gap-3 rounded-lg border border-brand-orange bg-brand-orange/10 px-4 py-3">
      <Clock className="mt-0.5 size-5 shrink-0 text-brand-orange" aria-hidden />
      <div className="flex flex-col gap-1 text-sm text-muted-foreground">
        {title && <p className="font-semibold text-foreground">{title}</p>}
        <div>{children}</div>
      </div>
    </div>
  );
}
