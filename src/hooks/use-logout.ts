import { useLogoutMutation } from "@/redux/apis/auth.api";
import { baseApi } from "@/redux/baseApi";
import { removeAuthInfo } from "@/redux/features/auth.slice";
import { useAppDispatch, useAppSelector } from "@/redux/hooks";
import { PATHS } from "@/routes/paths";
import { useNavigate } from "react-router";

/** Ends the Supabase session, clears the saved user and cached API data. */
export function useLogout() {
  const dispatch = useAppDispatch();
  const navigate = useNavigate();
  const accessToken = useAppSelector((state) => state.auth.accessToken);
  const [logout, { isLoading }] = useLogoutMutation();

  const signOut = async () => {
    // The local sign-out happens even if the server call fails.
    if (accessToken) await logout(accessToken);
    dispatch(removeAuthInfo());
    dispatch(baseApi.util.resetApiState());
    navigate(PATHS.home, { replace: true });
  };

  return { signOut, isLoading };
}
