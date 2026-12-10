import type { T_reward_action } from "@/types/admin-referral";

type ActionCopy = {
  title: string;
  description: string;
  notice: string;
  placeholder: string;
  submit: string;
  success: string;
  /** Approval works without a note; hold and reject need a reason. */
  reasonRequired: boolean;
};

export const REWARD_ACTION_COPY: Record<T_reward_action, ActionCopy> = {
  approve: {
    title: "Approve Reward",
    description: "Qualify and approve this referral reward for payout",
    notice:
      "Approving will immediately transition this reward out of holding/review status and make it available for user payout or wallet credit.",
    placeholder: "Optional approval note (e.g., Task completion verified)",
    submit: "Approve Reward",
    success: "Reward approved successfully.",
    reasonRequired: false,
  },
  hold: {
    title: "Place Reward on Hold",
    description: "Suspend reward payout for manual investigation",
    notice:
      "Putting this reward on hold temporarily pauses disbursement. Provide a clear reason for the audit trail.",
    placeholder: "e.g., Manual security review, suspicious activity check",
    submit: "Place on Hold",
    success: "Reward placed on hold successfully.",
    reasonRequired: true,
  },
  reject: {
    title: "Reject Reward",
    description: "Permanently disqualify this referral reward",
    notice:
      "This action is irreversible. The reward will be marked as rejected and funds will not be disbursed to the recipient.",
    placeholder: "e.g., Self-referral detected, failed eligibility criteria",
    submit: "Reject Reward",
    success: "Reward rejected successfully.",
    reasonRequired: true,
  },
};

/** Sent when an approval has no note, as in the Flutter app. */
export const DEFAULT_APPROVAL_REASON = "Approved by admin";
