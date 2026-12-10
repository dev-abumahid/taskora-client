import { StarRating } from "@/components/shared/star-rating";
import { Avatar, AvatarFallback, AvatarImage } from "@/components/ui/avatar";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuSeparator,
  DropdownMenuTrigger,
} from "@/components/ui/dropdown-menu";
import { getApiErrorMessage } from "@/lib/api-error";
import { formatMoney } from "@/lib/format";
import { useCreateConversationMutation } from "@/redux/apis/chat.api";
import {
  useDeclineBidMutation,
  useSelectBidMutation,
} from "@/redux/apis/seeker.api";
import { PATHS } from "@/routes/paths";
import type { T_job_bid } from "@/types/seeker";
import { Mail, MoreVertical, Trash2 } from "lucide-react";
import { useState } from "react";
import { useNavigate } from "react-router";
import { getProviderInitials, getProviderName } from "./bid-helpers";

type BidCardProps = {
  bid: T_job_bid;
  onAcceptSuccess: (bid: T_job_bid) => void;
};

/** One provider's bid on a seeker's task (`_BidsInfo` in Flutter). */
export function BidCard({ bid, onAcceptSuccess }: BidCardProps) {
  const navigate = useNavigate();
  const [actionError, setActionError] = useState<string | null>(null);

  const [selectBid, { isLoading: isSelecting }] = useSelectBidMutation();
  const [declineBid, { isLoading: isDeclining }] = useDeclineBidMutation();
  const [createConversation, { isLoading: isMessaging }] =
    useCreateConversationMutation();

  const providerName = getProviderName(bid.provider);
  const rating = bid.provider.avgRating ?? 0;
  const unreadCount = bid.unreadMessageCount ?? 0;
  const currency = bid.currency ?? "AUD";

  const handleAcceptOffer = async () => {
    setActionError(null);
    try {
      await selectBid({ jobId: bid.job.id, bidId: bid.id }).unwrap();
      onAcceptSuccess(bid);
    } catch (err) {
      const msg = getApiErrorMessage(
        err as Parameters<typeof getApiErrorMessage>[0],
        "Failed to select bidder.",
      );
      if (msg.toLowerCase().includes("already been selected")) {
        onAcceptSuccess(bid);
        return;
      }
      setActionError(msg);
    }
  };

  const handleSendMessage = async () => {
    setActionError(null);
    if (bid.conversationId) {
      navigate(PATHS.roleMessages("seeker", bid.conversationId));
      return;
    }

    try {
      const response = await createConversation({
        recipientId: bid.provider.id,
        body: `Hi, I'm interested in your bid for ${bid.job.title}`,
        jobId: bid.job.id,
      }).unwrap();

      if (response.data?.id) {
        navigate(PATHS.roleMessages("seeker", response.data.id));
      }
    } catch (err) {
      setActionError(
        getApiErrorMessage(
          err as Parameters<typeof getApiErrorMessage>[0],
          "Failed to start conversation.",
        ),
      );
    }
  };

  const handleDeclineBid = async () => {
    setActionError(null);
    try {
      await declineBid({ bidId: bid.id, jobId: bid.job.id }).unwrap();
    } catch (err) {
      setActionError(
        getApiErrorMessage(
          err as Parameters<typeof getApiErrorMessage>[0],
          "Failed to decline bid.",
        ),
      );
    }
  };

  return (
    <article className="flex flex-col gap-4 rounded-xl border bg-card p-4 shadow-sm sm:p-5">
      <div className="flex flex-col gap-4 md:flex-row md:items-start md:gap-8">
        <div className="flex items-start gap-3.5 md:block">
          <Avatar className="size-15 shrink-0 md:size-40">
            <AvatarImage
              src={bid.provider.avatarUrl ?? undefined}
              alt={providerName}
            />
            <AvatarFallback className="text-base font-semibold md:text-2xl">
              {getProviderInitials(providerName)}
            </AvatarFallback>
          </Avatar>

          <div className="min-w-0 flex-1 md:hidden">
            <div className="flex items-center gap-2">
              <h2 className="truncate text-base font-semibold text-foreground">
                {providerName}
              </h2>
              {unreadCount > 0 && (
                <Badge variant="destructive" className="rounded-full px-1.5 py-0 text-[10px]">
                  {unreadCount}
                </Badge>
              )}
            </div>
            <div className="mt-1 flex items-center gap-1.5">
              <span className="rounded bg-primary px-1.5 py-0.5 text-xs font-medium text-primary-foreground">
                {rating.toFixed(1)}
              </span>
              <StarRating rating={rating} />
            </div>
            <div className="mt-2 flex items-center gap-1.5 text-xs text-muted-foreground">
              <Mail className="size-3.5 shrink-0" aria-hidden />
              <span className="truncate">
                {bid.provider.email ?? "No email provided"}
              </span>
            </div>
          </div>

          <DropdownMenu>
            <DropdownMenuTrigger asChild>
              <Button
                type="button"
                variant="ghost"
                size="icon"
                className="md:hidden"
                aria-label={`More actions for ${providerName}`}
              >
                <MoreVertical className="size-4" />
              </Button>
            </DropdownMenuTrigger>
            <DropdownMenuContent align="end">
              <DropdownMenuItem
                disabled={isMessaging}
                onSelect={() => void handleSendMessage()}
              >
                <Mail className="size-4" />
                Send Message
              </DropdownMenuItem>
              <DropdownMenuSeparator />
              <DropdownMenuItem
                variant="destructive"
                disabled={isDeclining}
                onSelect={() => void handleDeclineBid()}
              >
                <Trash2 className="size-4" />
                Delete Bid
              </DropdownMenuItem>
            </DropdownMenuContent>
          </DropdownMenu>
        </div>

        <div className="flex min-w-0 flex-1 flex-col gap-3">
          <div className="hidden md:flex md:flex-col md:gap-2.5">
            <div className="flex items-center gap-2.5">
              <h2 className="truncate text-xl font-semibold text-foreground">
                {providerName}
              </h2>
              {unreadCount > 0 && (
                <Badge variant="destructive" className="rounded-full px-2 py-0.5 text-xs">
                  {unreadCount}
                </Badge>
              )}
            </div>

            <div className="flex items-center gap-2 text-sm text-muted-foreground">
              <Mail className="size-4 shrink-0" aria-hidden />
              <span>{bid.provider.email ?? "No email provided"}</span>
            </div>

            <div className="flex items-center gap-2">
              <span className="rounded-md bg-primary px-2 py-0.5 text-xs font-medium text-primary-foreground">
                {rating.toFixed(1)}
              </span>
              <StarRating rating={rating} />
            </div>
          </div>

          <div className="flex items-center gap-3 md:pt-1">
            <Button
              type="button"
              className="h-11 flex-1 md:h-10 md:max-w-60"
              disabled={isSelecting || isDeclining}
              onClick={() => void handleAcceptOffer()}
            >
              {isSelecting ? "Selecting..." : "Accept Offer"}
            </Button>

            <Button
              type="button"
              variant="outline"
              className="hidden h-10 flex-1 md:inline-flex md:max-w-60"
              disabled={isMessaging}
              onClick={() => void handleSendMessage()}
            >
              {isMessaging ? "Opening..." : "Send Message"}
            </Button>

            <Button
              type="button"
              variant="secondary"
              size="icon"
              className="hidden size-10 shrink-0 md:inline-flex"
              disabled={isDeclining}
              onClick={() => void handleDeclineBid()}
              aria-label={`Delete bid from ${providerName}`}
            >
              <Trash2 className="size-4 text-destructive" />
            </Button>

            <div className="ml-auto flex shrink-0 flex-col items-center rounded-lg bg-muted px-3.5 py-2 text-center">
              <span className="text-base font-bold text-foreground md:text-lg">
                {formatMoney(bid.offerPrice, currency)}
              </span>
              <span className="text-[11px] font-medium text-muted-foreground md:text-xs">
                {bid.job.isLongTerm ? "For Long Term" : "For One Time"}
              </span>
            </div>
          </div>
        </div>
      </div>

      {actionError && (
        <p role="alert" className="text-sm text-destructive">
          {actionError}
        </p>
      )}
    </article>
  );
}
