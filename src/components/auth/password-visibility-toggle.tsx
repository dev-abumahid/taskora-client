import { Eye, EyeOff } from "lucide-react";

type PasswordVisibilityToggleProps = {
  visible: boolean;
  onToggle: () => void;
  controls: string;
};

export function PasswordVisibilityToggle({
  visible,
  onToggle,
  controls,
}: PasswordVisibilityToggleProps) {
  const Icon = visible ? Eye : EyeOff;
  return (
    <button
      type="button"
      onClick={onToggle}
      aria-controls={controls}
      aria-label={visible ? "Hide password" : "Show password"}
      className="inline-flex items-center gap-1.5 rounded-md font-sans text-sm text-muted-foreground hover:text-foreground focus-visible:ring-2 focus-visible:ring-ring focus-visible:outline-none"
    >
      <Icon className="size-4" aria-hidden />
      {visible ? "Show" : "Hide"}
    </button>
  );
}
