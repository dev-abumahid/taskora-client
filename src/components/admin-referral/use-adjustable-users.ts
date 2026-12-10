import { useDebouncedValue } from "@/hooks/use-debounced-value";
import {
  useGetAdminProvidersQuery,
  useGetAdminSeekersQuery,
} from "@/redux/apis/admin.api";
import type {
  T_adjustable_user,
  T_referral_program,
} from "@/types/admin-referral";

const roleName = (role: T_referral_program) =>
  role === "provider" ? "Service Provider" : "Service Seeker";

/**
 * First page of providers or seekers matching `search` (debounced 350 ms,
 * like the Flutter dialog). Only the list for `role` is requested.
 */
export function useAdjustableUsers(
  role: T_referral_program,
  search: string,
  skip: boolean,
) {
  const term = useDebouncedValue(search.trim(), 350);
  const query = { page: 1, ...(term ? { search: term } : {}) };
  const providers = useGetAdminProvidersQuery(query, {
    skip: skip || role !== "provider",
  });
  const seekers = useGetAdminSeekersQuery(query, {
    skip: skip || role !== "seeker",
  });

  const active = role === "provider" ? providers : seekers;
  const users: T_adjustable_user[] =
    role === "provider"
      ? (providers.data?.data?.items ?? []).map((provider) => ({
          id: provider.id,
          name: provider.name || "Unnamed Provider",
          subtitle: provider.category || roleName(role),
          role,
        }))
      : (seekers.data?.data?.items ?? []).map((seeker) => ({
          id: seeker.id,
          name: seeker.name || "Unnamed Seeker",
          subtitle: seeker.email || roleName(role),
          role,
        }));

  return {
    users,
    term,
    isFetching: active.isFetching || term !== search.trim(),
    isError: active.isError,
    refetch: active.refetch,
  };
}
