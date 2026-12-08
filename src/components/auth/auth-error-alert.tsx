import { CircleAlert } from "lucide-react";

type AuthErrorAlertProps = {
  message: string | null;
};

export function AuthErrorAlert({ message }: AuthErrorAlertProps) {
  if (!message) return null;
  return (
    <div
      role="alert"
      className="flex items-start gap-2 rounded-xl bg-destructive/10 px-4 py-3 text-sm text-destructive"
    >
      <CircleAlert className="mt-0.5 size-4 shrink-0" aria-hidden />
      <p>{message}</p>
    </div>
  );
}
