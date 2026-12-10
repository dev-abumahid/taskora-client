import { QueryState } from "@/components/shared/query-state";
import { Skeleton } from "@/components/ui/skeleton";
import { useGetVerificationSubmissionsQuery } from "@/redux/apis/admin.api";
import type { T_verification_status } from "@/types/admin";
import { VerificationSubmissionItem } from "./verification-submission-item";

type VerificationSubmissionListProps = {
  status: T_verification_status;
  month?: number;
};

/** Submissions under one status tab, optionally for one month. */
export function VerificationSubmissionList({
  status,
  month,
}: VerificationSubmissionListProps) {
  const { data, isFetching, isError, refetch } =
    useGetVerificationSubmissionsQuery({ status, month });
  const submissions = data ?? [];

  return (
    <QueryState
      isLoading={isFetching}
      isError={isError}
      isEmpty={submissions.length === 0}
      onRetry={refetch}
      loading={
        <div className="space-y-3" aria-busy="true">
          {Array.from({ length: 5 }, (_, index) => (
            <Skeleton key={index} className="h-20 rounded-xl" />
          ))}
        </div>
      }
      errorMessage="We couldn't load the verifications."
      emptyMessage="No verifications found."
      className="rounded-xl border bg-card"
    >
      <ul className="space-y-3">
        {submissions.map((submission) => (
          <li key={submission.id}>
            <VerificationSubmissionItem
              submission={submission}
              status={status}
            />
          </li>
        ))}
      </ul>
    </QueryState>
  );
}
