import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { getApiErrorMessage } from "@/lib/api-error";
import { useDeleteMyAccountMutation } from "@/redux/apis/provider-settings.api";
import { baseApi } from "@/redux/baseApi";
import { removeAuthInfo } from "@/redux/features/auth.slice";
import { useAppDispatch } from "@/redux/hooks";
import { PATHS } from "@/routes/paths";
import { LoaderCircle, Trash2 } from "lucide-react";
import { useState } from "react";
import { useNavigate } from "react-router";
import { SettingsAlert } from "./settings-card";

/** Danger zone card with confirmation modal for permanent account deletion. */
export function DeleteAccountSection() {
  const dispatch = useAppDispatch();
  const navigate = useNavigate();
  const [deleteAccount, { isLoading }] = useDeleteMyAccountMutation();
  const [open, setOpen] = useState(false);
  const [errorMsg, setErrorMsg] = useState<string | null>(null);

  const handleConfirmDelete = async () => {
    setErrorMsg(null);
    try {
      await deleteAccount().unwrap();
      dispatch(removeAuthInfo());
      dispatch(baseApi.util.resetApiState());
      setOpen(false);
      navigate(PATHS.home, { replace: true });
    } catch (error) {
      setErrorMsg(
        getApiErrorMessage(
          error as Parameters<typeof getApiErrorMessage>[0],
          "Failed to delete account. Please try again.",
        ),
      );
    }
  };

  return (
    <>
      <div className="flex flex-col gap-4 rounded-xl border border-destructive/60 bg-destructive/10 p-5">
        <div className="flex items-start gap-3">
          <Trash2
            className="mt-0.5 size-5 shrink-0 text-destructive"
            aria-hidden
          />
          <div className="space-y-1">
            <h3 className="text-base font-semibold text-destructive">
              Delete Account
            </h3>
            <p className="text-xs leading-relaxed text-destructive/90">
              Permanently delete your account and all associated information.
              This includes your profile, bookings, saved providers, payment
              history, and messages. This action cannot be undone.
            </p>
          </div>
        </div>
        <div>
          <Button
            type="button"
            variant="outline"
            onClick={() => setOpen(true)}
            className="border-destructive text-destructive hover:bg-destructive/10 hover:text-destructive dark:border-destructive"
          >
            <Trash2 className="size-4" aria-hidden />
            Delete Account
          </Button>
        </div>
      </div>

      <Dialog open={open} onOpenChange={setOpen}>
        <DialogContent className="sm:max-w-md">
          <DialogHeader>
            <DialogTitle className="text-destructive">
              Delete Account Permanently?
            </DialogTitle>
            <DialogDescription>
              This action is permanent and cannot be undone. All your profile
              data, bookings, and messages will be permanently removed.
            </DialogDescription>
          </DialogHeader>
          {errorMsg && <SettingsAlert type="error" message={errorMsg} />}
          <DialogFooter>
            <Button
              type="button"
              variant="outline"
              disabled={isLoading}
              onClick={() => setOpen(false)}
            >
              Cancel
            </Button>
            <Button
              type="button"
              variant="destructive"
              disabled={isLoading}
              onClick={() => void handleConfirmDelete()}
            >
              {isLoading && (
                <LoaderCircle className="size-4 animate-spin" aria-hidden />
              )}
              Yes, Delete Account
            </Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>
    </>
  );
}
