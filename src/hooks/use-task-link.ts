import { useAppSelector } from "@/redux/hooks";
import { PATHS } from "@/routes/paths";

/**
 * Where a public task card leads (same rules as the Flutter landing page):
 * guests log in first, providers open the feed item, seekers the preview.
 */
export function useTaskLink() {
  const { id: userId, role } = useAppSelector((state) => state.auth);

  return (jobId: string) => {
    if (!userId) {
      const redirectTo = PATHS.providerFeedDetails(jobId);
      return `${PATHS.login}?role=provider&redirectTo=${encodeURIComponent(redirectTo)}`;
    }
    return role === "provider"
      ? PATHS.providerFeedDetails(jobId)
      : PATHS.taskPreview(jobId);
  };
}
