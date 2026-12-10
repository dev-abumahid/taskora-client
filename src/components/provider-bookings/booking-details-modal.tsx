import { PhotoGallery } from "@/components/shared/photo-gallery";
import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogContent,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { Separator } from "@/components/ui/separator";
import { Skeleton } from "@/components/ui/skeleton";
import { getApiErrorMessage } from "@/lib/api-error";
import {
  useGetBookingByIdQuery,
  useUpdateBookingStatusMutation,
} from "@/redux/apis/booking.api";
import type { T_booking_detail, T_booking_status_action } from "@/types/booking";
import { Check, LoaderCircle, MessageCircle, X } from "lucide-react";
import type { ReactNode } from "react";
import { useState } from "react";
import { useNavigate } from "react-router";
import { BookingStatusBadge } from "./booking-status-badge";
import { durationLabel } from "./booking-tabs-config";

const PENDING_STATUSES = new Set(["pending", "posted", "bidding", "selected"]);

type BookingDetailsModalProps = {
  bookingId: string | null;
  open: boolean;
  onOpenChange: (open: boolean) => void;
};

/** Modal showing full booking details with approve/reject and message actions. */
export function BookingDetailsModal({
  bookingId,
  open,
  onOpenChange,
}: BookingDetailsModalProps) {
  const {
    data: detail,
    isLoading,
    isError,
    refetch,
  } = useGetBookingByIdQuery(bookingId ?? "", {
    skip: !open || !bookingId,
  });

  const [updateStatus, { isLoading: isUpdating }] =
    useUpdateBookingStatusMutation();
  const [pendingAction, setPendingAction] =
    useState<T_booking_status_action | null>(null);
  const [actionError, setActionError] = useState<string | null>(null);

  const handleOpenChange = (nextOpen: boolean) => {
    if (!nextOpen) {
      setActionError(null);
      setPendingAction(null);
    }
    onOpenChange(nextOpen);
  };

  const handleStatusUpdate = async (status: T_booking_status_action) => {
    if (!detail) return;
    setActionError(null);
    setPendingAction(status);
    try {
      await updateStatus({ id: detail.id, status }).unwrap();
      handleOpenChange(false);
    } catch (error) {
      const fallback =
        status === "selected"
          ? "Failed to approve booking. Please try again."
          : "Failed to reject booking. Please try again.";
      setActionError(
        getApiErrorMessage(
          error as Parameters<typeof getApiErrorMessage>[0],
          fallback,
        ),
      );
    } finally {
      setPendingAction(null);
    }
  };

  const showActions =
    !isLoading &&
    !isError &&
    Boolean(detail) &&
    PENDING_STATUSES.has(detail?.status ?? "");

  return (
    <Dialog open={open} onOpenChange={handleOpenChange}>
      <DialogContent className="flex max-h-[85vh] flex-col gap-0 p-0 sm:max-w-155">
        <DialogHeader className="border-b px-6 py-4 pr-12">
          <DialogTitle className="text-lg font-bold sm:text-xl">
            Booked Service Details
          </DialogTitle>
        </DialogHeader>

        <div className="flex-1 overflow-y-auto px-6 py-5">
          {isLoading ? (
            <BookingDetailsSkeleton />
          ) : isError || !detail ? (
            <div className="flex flex-col items-center justify-center gap-3 py-10 text-center">
              <p className="text-sm text-muted-foreground">
                Could not load booking details.
              </p>
              <Button variant="outline" size="sm" onClick={() => void refetch()}>
                Retry
              </Button>
            </div>
          ) : (
            <BookingDetailsBody
              detail={detail}
              onClose={() => handleOpenChange(false)}
            />
          )}
        </div>

        {showActions && (
          <DialogFooter className="mx-0 mb-0 flex-col gap-3 rounded-b-xl border-t bg-card px-6 py-4 sm:flex-col">
            {actionError && (
              <p role="alert" className="text-sm text-destructive">
                {actionError}
              </p>
            )}
            <div className="flex w-full flex-col gap-3 sm:flex-row">
              <Button
                type="button"
                variant="outline"
                disabled={isUpdating}
                onClick={() => void handleStatusUpdate("rejected")}
                className="h-11 flex-1 border-destructive text-destructive hover:bg-destructive/10 hover:text-destructive dark:border-destructive"
              >
                {isUpdating && pendingAction === "rejected" ? (
                  <LoaderCircle className="size-4 animate-spin" aria-hidden />
                ) : (
                  <X className="size-4" aria-hidden />
                )}
                Reject
              </Button>
              <Button
                type="button"
                disabled={isUpdating}
                onClick={() => void handleStatusUpdate("selected")}
                className="h-11 flex-1 bg-success text-primary-foreground hover:bg-success/90"
              >
                {isUpdating && pendingAction === "selected" ? (
                  <LoaderCircle className="size-4 animate-spin" aria-hidden />
                ) : (
                  <Check className="size-4" aria-hidden />
                )}
                Approve
              </Button>
            </div>
          </DialogFooter>
        )}
      </DialogContent>
    </Dialog>
  );
}

function BookingDetailsSkeleton() {
  return (
    <div className="flex flex-col gap-4 py-2" aria-busy="true">
      <Skeleton className="h-5 w-32" />
      <Skeleton className="h-16 w-full" />
      <Skeleton className="h-5 w-3/4" />
      <Skeleton className="h-5 w-2/3" />
      <Skeleton className="h-5 w-1/2" />
    </div>
  );
}

function BookingDetailsBody({
  detail,
  onClose,
}: {
  detail: T_booking_detail;
  onClose: () => void;
}) {
  const navigate = useNavigate();
  const [chatError, setChatError] = useState<string | null>(null);

  const handleMessageSeeker = () => {
    setChatError(null);
    if (detail.conversationId) {
      onClose();
      navigate(`/dashboard/provider/message/${detail.conversationId}`);
      return;
    }
    if (!detail.clientId) {
      setChatError(
        "Cannot start chat: Seeker ID or Conversation ID is missing.",
      );
      return;
    }
    onClose();
    navigate("/dashboard/provider/message");
  };

  const durationRange = [
    detail.durationFrom ? `From ${detail.durationFrom}` : null,
    detail.durationDays ?? null,
  ]
    .filter(Boolean)
    .join(" - ");

  return (
    <div className="flex flex-col gap-4">
      <div className="flex flex-wrap items-center justify-between gap-2">
        {detail.description ? (
          <h3 className="text-sm font-semibold text-foreground">Description</h3>
        ) : (
          <span />
        )}
        <Button type="button" size="sm" onClick={handleMessageSeeker}>
          <MessageCircle className="size-4" aria-hidden />
          Message Seeker
        </Button>
      </div>

      {chatError && (
        <p role="alert" className="text-sm text-destructive">
          {chatError}
        </p>
      )}

      {detail.description && (
        <p className="text-sm leading-relaxed text-muted-foreground">
          {detail.description}
        </p>
      )}

      <div className="flex flex-col gap-3">
        <InfoRow label="Category" value={detail.categoryName || "N/A"} />
        <InfoRow label="Duration">
          <div className="flex flex-wrap items-baseline gap-2">
            <span className="text-sm font-semibold text-foreground">
              {durationLabel(detail.durationMonths)}
            </span>
            {durationRange && (
              <span className="text-xs text-muted-foreground">
                {durationRange}
              </span>
            )}
          </div>
        </InfoRow>
        {detail.locationText && (
          <InfoRow label="Location" value={detail.locationText} />
        )}
        <InfoRow label="Status">
          <BookingStatusBadge status={detail.status} />
        </InfoRow>
        {detail.clientName && (
          <InfoRow label="Client" value={detail.clientName} />
        )}
      </div>

      {detail.photoUrls.length > 0 && (
        <>
          <Separator />
          <div className="flex flex-col gap-3">
            <h3 className="text-sm font-semibold text-foreground">Photos</h3>
            <PhotoGallery
              urls={detail.photoUrls}
              label={detail.categoryName || "Booking"}
            />
          </div>
        </>
      )}
    </div>
  );
}

function InfoRow({
  label,
  value,
  children,
}: {
  label: string;
  value?: string;
  children?: ReactNode;
}) {
  return (
    <div className="grid grid-cols-1 gap-1 sm:grid-cols-[120px_1fr] sm:items-start sm:gap-2">
      <span className="text-sm font-semibold text-foreground">{label} :</span>
      <div>
        {children ?? (
          <span className="text-sm font-semibold text-foreground">{value}</span>
        )}
      </div>
    </div>
  );
}
