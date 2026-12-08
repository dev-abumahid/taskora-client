import { Headset } from "lucide-react";
import { HelpIcon } from "./help-icon";

export function HelpIntroCard() {
  return (
    <div className="flex items-start gap-4 rounded-xl border border-primary/20 bg-accent p-4 sm:p-6">
      <HelpIcon icon={Headset} />
      <div className="flex flex-col gap-1">
        <h2 className="text-xl font-extrabold text-foreground sm:text-2xl">
          Support that keeps you moving
        </h2>
        <p className="leading-relaxed text-muted-foreground">
          Taskora connects people who need services with trusted professionals.
          We are here to help keep every task safe, smooth, and easy to manage.
        </p>
      </div>
    </div>
  );
}
