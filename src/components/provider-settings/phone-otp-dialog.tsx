import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { Input } from "@/components/ui/input";
import { getApiErrorMessage } from "@/lib/api-error";
import {
  useSendPhoneOtpMutation,
  useVerifyPhoneOtpMutation,
} from "@/redux/apis/provider-settings.api";
import { LoaderCircle } from "lucide-react";
import { useEffect, useState } from "react";
import { useForm } from "react-hook-form";
import { SettingsAlert } from "./settings-card";

/** Seconds before another code can be requested. */
const RESEND_AFTER = 60;

type OtpValues = { code: string };
type Notice = { type: "error" | "success"; message: string };

const errorText = (error: unknown, fallback: string) =>
  getApiErrorMessage(
    error as Parameters<typeof getApiErrorMessage>[0],
    fallback,
  );

const formatTime = (seconds: number) =>
  `${String(Math.floor(seconds / 60)).padStart(2, "0")}:${String(seconds % 60).padStart(2, "0")}`;

/**
 * "Verify" button for the profile's phone: sends a one-time code, then
 * checks the 6 digits the user types (showVerifyOtpDialog in Flutter).
 */
export function PhoneOtpDialog() {
  const [open, setOpen] = useState(false);
  const [sendOtp, sendState] = useSendPhoneOtpMutation();
  const [verifyOtp, verifyState] = useVerifyPhoneOtpMutation();
  const [notice, setNotice] = useState<Notice | null>(null);
  const [sentAt, setSentAt] = useState<number | null>(null);
  const [now, setNow] = useState(() => Date.now());
  const {
    register,
    handleSubmit,
    reset,
    formState: { errors },
  } = useForm<OtpValues>({ defaultValues: { code: "" } });

  // Tick once a second while the resend countdown runs.
  useEffect(() => {
    if (!open || sentAt === null) return;
    const timer = window.setInterval(() => setNow(Date.now()), 1000);
    return () => window.clearInterval(timer);
  }, [open, sentAt]);

  const remaining =
    sentAt === null
      ? 0
      : Math.max(0, RESEND_AFTER - Math.floor((now - sentAt) / 1000));

  const send = async () => {
    setNotice(null);
    try {
      const message = await sendOtp().unwrap();
      setSentAt(Date.now());
      setNow(Date.now());
      setNotice({ type: "success", message });
    } catch (error) {
      setNotice({
        type: "error",
        message: errorText(error, "Failed to send the verification code."),
      });
    }
  };

  const start = () => {
    reset();
    setSentAt(null);
    setOpen(true);
    void send();
  };

  const onSubmit = handleSubmit(async ({ code }) => {
    setNotice(null);
    try {
      await verifyOtp(code).unwrap();
      setOpen(false);
    } catch (error) {
      setNotice({
        type: "error",
        message: errorText(error, "Invalid or expired code. Please try again."),
      });
    }
  });

  const waitingForFirstCode = sendState.isLoading && sentAt === null;

  return (
    <>
      <Button
        type="button"
        variant="outline"
        className="shrink-0"
        onClick={start}
      >
        Verify
      </Button>
      <Dialog open={open} onOpenChange={setOpen}>
        <DialogContent className="sm:max-w-md">
          <DialogHeader>
            <DialogTitle>Verify Phone Number</DialogTitle>
            <DialogDescription>
              Enter the 6-digit code we sent to your phone.
            </DialogDescription>
          </DialogHeader>

          {waitingForFirstCode ? (
            <p
              role="status"
              className="flex items-center justify-center gap-2 py-6 text-sm text-muted-foreground"
            >
              <LoaderCircle className="size-4 animate-spin" aria-hidden />
              Generating verification code...
            </p>
          ) : (
            <form
              noValidate
              onSubmit={onSubmit}
              className="flex flex-col gap-4"
            >
              <div className="flex flex-col gap-1.5">
                <label
                  htmlFor="phone-otp"
                  className="text-xs font-semibold text-foreground"
                >
                  Verification code
                </label>
                <Input
                  id="phone-otp"
                  inputMode="numeric"
                  autoComplete="one-time-code"
                  maxLength={6}
                  placeholder="000000"
                  disabled={sentAt === null}
                  className="h-12 text-center font-mono text-xl tracking-[0.5em]"
                  aria-invalid={Boolean(errors.code)}
                  {...register("code", {
                    required: "Please enter the 6-digit code",
                    pattern: {
                      value: /^\d{6}$/,
                      message: "Please enter the 6-digit code",
                    },
                  })}
                />
                {errors.code && (
                  <span className="text-xs text-destructive">
                    {errors.code.message}
                  </span>
                )}
              </div>

              {notice && (
                <SettingsAlert type={notice.type} message={notice.message} />
              )}

              <div className="flex items-center justify-between gap-2 text-sm">
                <span className="text-muted-foreground">
                  Didn't get a code?
                </span>
                {remaining > 0 ? (
                  <span className="text-muted-foreground tabular-nums">
                    Resend in {formatTime(remaining)}
                  </span>
                ) : (
                  <Button
                    type="button"
                    variant="link"
                    className="h-auto p-0"
                    disabled={sendState.isLoading || verifyState.isLoading}
                    onClick={() => void send()}
                  >
                    {sendState.isLoading ? "Sending..." : "Resend"}
                  </Button>
                )}
              </div>

              <DialogFooter>
                <Button
                  type="button"
                  variant="outline"
                  onClick={() => setOpen(false)}
                >
                  {sentAt === null ? "Close" : "Cancel"}
                </Button>
                <Button
                  type="submit"
                  disabled={sentAt === null || verifyState.isLoading}
                >
                  {verifyState.isLoading && (
                    <LoaderCircle
                      className="animate-spin"
                      data-icon="inline-start"
                    />
                  )}
                  {verifyState.isLoading ? "Verifying..." : "Verify"}
                </Button>
              </DialogFooter>
            </form>
          )}
        </DialogContent>
      </Dialog>
    </>
  );
}
