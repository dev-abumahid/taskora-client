import { Button } from "@/components/ui/button";
import { Loader2 } from "lucide-react";

type GoogleSignInButtonProps = {
  onClick: () => void;
  isLoading?: boolean;
  disabled?: boolean;
};

export function GoogleSignInButton({
  onClick,
  isLoading = false,
  disabled = false,
}: GoogleSignInButtonProps) {
  return (
    <Button
      type="button"
      variant="outline"
      onClick={onClick}
      disabled={disabled || isLoading}
      className="h-12 w-full gap-3 rounded-full text-sm font-medium"
    >
      {isLoading ? (
        <Loader2 className="size-5 animate-spin text-primary" aria-hidden />
      ) : (
        <img src="/icons/google.svg" alt="" aria-hidden className="size-5" />
      )}
      Continue with Google
    </Button>
  );
}
