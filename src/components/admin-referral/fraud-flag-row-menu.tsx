import { Button } from "@/components/ui/button";
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuTrigger,
} from "@/components/ui/dropdown-menu";
import { FileSearch, Gavel, MoreVertical } from "lucide-react";

type FraudFlagRowMenuProps = {
  onInspect: () => void;
  onReview: () => void;
};

/** Inspect the evidence, or review and resolve the flag. */
export function FraudFlagRowMenu({
  onInspect,
  onReview,
}: FraudFlagRowMenuProps) {
  return (
    <DropdownMenu modal={false}>
      <DropdownMenuTrigger asChild>
        <Button
          type="button"
          variant="ghost"
          size="icon-sm"
          aria-label="Flag options"
          title="Flag options"
          className="text-muted-foreground"
        >
          <MoreVertical />
        </Button>
      </DropdownMenuTrigger>
      <DropdownMenuContent align="end" className="w-48">
        <DropdownMenuItem onSelect={onInspect}>
          <FileSearch aria-hidden />
          Inspect Evidence
        </DropdownMenuItem>
        <DropdownMenuItem onSelect={onReview}>
          <Gavel aria-hidden />
          Review & Resolve
        </DropdownMenuItem>
      </DropdownMenuContent>
    </DropdownMenu>
  );
}
