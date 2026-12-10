import { getApiErrorMessage } from "@/lib/api-error";
import {
  useSubmitBidMutation,
  useUpdateBidMutation,
} from "@/redux/apis/bid.api";
import type { FetchBaseQueryError } from "@reduxjs/toolkit/query";
import type { T_bid_body, T_job_my_bid } from "@/types/provider";
import { useState } from "react";

export type BidFeedback = { type: "success" | "error"; message: string };

/**
 * Sends a new bid, or updates the existing one. The job details reload
 * afterwards, so the panel switches to "Update Bid" with the saved amount.
 */
export function usePlaceBid(jobId: string, myBid?: T_job_my_bid | null) {
  const [submitBid, submitState] = useSubmitBidMutation();
  const [updateBid, updateState] = useUpdateBidMutation();
  const [feedback, setFeedback] = useState<BidFeedback | null>(null);
  const isUpdate = Boolean(myBid);

  const placeBid = async (body: T_bid_body) => {
    setFeedback(null);
    try {
      if (myBid) await updateBid({ ...body, bidId: myBid.id, jobId }).unwrap();
      else await submitBid({ ...body, jobId }).unwrap();
      setFeedback({
        type: "success",
        message: isUpdate
          ? "Bid updated successfully!"
          : "Bid submitted successfully!",
      });
    } catch (error) {
      setFeedback({
        type: "error",
        message: getApiErrorMessage(
          error as FetchBaseQueryError,
          `Failed to ${isUpdate ? "update" : "submit"} bid. Please try again.`,
        ),
      });
    }
  };

  return {
    placeBid,
    isUpdate,
    isSubmitting: submitState.isLoading || updateState.isLoading,
    feedback,
  };
}
