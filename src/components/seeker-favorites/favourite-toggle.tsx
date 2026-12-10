import {
  Tooltip,
  TooltipContent,
  TooltipTrigger,
} from "@/components/ui/tooltip";
import {
  useAddFavouriteProviderMutation,
  useRemoveFavouriteProviderMutation,
} from "@/redux/apis/seeker.api";
import { cn } from "cn";
import { LoaderCircle, Star } from "lucide-react";
import { useState } from "react";

type FavouriteToggleProps = {
  providerId: string;
  providerName: string;
  isFavourite: boolean;
};

/** Star that saves or removes a provider from the seeker's favourites. */
export function FavouriteToggle({
  providerId,
  providerName,
  isFavourite,
}: FavouriteToggleProps) {
  const [add, addState] = useAddFavouriteProviderMutation();
  const [remove, removeState] = useRemoveFavouriteProviderMutation();
  const [failed, setFailed] = useState(false);
  const isLoading = addState.isLoading || removeState.isLoading;
  const label = isFavourite ? "Remove from favourites" : "Add to favourites";

  const toggle = async () => {
    setFailed(false);
    try {
      await (isFavourite ? remove(providerId) : add(providerId)).unwrap();
    } catch {
      setFailed(true);
    }
  };

  return (
    <div className="flex flex-col items-end gap-1">
      <Tooltip>
        <TooltipTrigger asChild>
          <button
            type="button"
            aria-label={`${label}: ${providerName}`}
            aria-pressed={isFavourite}
            disabled={isLoading}
            onClick={() => void toggle()}
            className={cn(
              "flex size-9 items-center justify-center rounded-full text-primary transition-colors focus-visible:ring-2 focus-visible:ring-ring/50 focus-visible:outline-none disabled:cursor-default",
              isFavourite
                ? "bg-primary/10"
                : "border border-primary/25 hover:bg-primary/5",
            )}
          >
            {isLoading ? (
              <LoaderCircle className="size-5 animate-spin" aria-hidden />
            ) : (
              <Star
                aria-hidden
                className={cn(
                  "size-5",
                  isFavourite ? "fill-primary" : "fill-transparent opacity-60",
                )}
              />
            )}
          </button>
        </TooltipTrigger>
        <TooltipContent>{label}</TooltipContent>
      </Tooltip>
      {failed && (
        <p role="alert" className="max-w-32 text-right text-[11px] text-destructive">
          Failed to update favourites. Please try again.
        </p>
      )}
    </div>
  );
}
