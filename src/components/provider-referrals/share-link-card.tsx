import { Button } from "@/components/ui/button";
import { useCopyToClipboard } from "@/hooks/use-copy-to-clipboard";
import {
  Check,
  Copy,
  MessageCircle,
  MessageSquareText,
  Send,
  Share2,
} from "lucide-react";
import { useState } from "react";
import { messengerUrl, smsUrl, whatsAppUrl } from "./referral-share";
import { REWARD_PROGRAMS, type T_reward_program } from "./reward-programs";

type ShareLinkCardProps = {
  referralCode: string;
  referralLink: string;
  /** The reward quoted in the shared message. */
  reward: number;
  program?: T_reward_program;
};

const SHARE_BUTTON = "h-10 flex-1 gap-2 px-2";

/** The referral link with Copy, and WhatsApp / Messenger / SMS sharing. */
export function ShareLinkCard({
  referralCode,
  referralLink,
  reward,
  program = "provider",
}: ShareLinkCardProps) {
  const config = REWARD_PROGRAMS[program];
  const { copied, copy } = useCopyToClipboard();
  const [notice, setNotice] = useState("");
  const message = config.shareMessage(referralCode, referralLink, reward);
  const disabled = !referralLink;

  const shareOnMessenger = async () => {
    const url = messengerUrl(referralLink);
    if (url) {
      window.open(url, "_blank", "noopener,noreferrer");
      return;
    }
    const ok = await copy(referralLink);
    window.open("https://www.messenger.com/", "_blank", "noopener,noreferrer");
    setNotice(
      ok
        ? "Link copied! Paste it in Messenger to share."
        : "Copy the link above and paste it in Messenger.",
    );
  };

  return (
    <section className="flex flex-col gap-4 rounded-xl border border-primary/20 bg-primary/5 p-4 sm:p-5">
      <h2 className="flex items-center gap-2 text-sm font-bold tracking-wide text-foreground">
        <Share2 className="size-5 text-primary" aria-hidden />
        SHARE YOUR REFERRAL LINK
      </h2>
      <div className="flex items-center gap-2 rounded-lg border bg-card py-1.5 pr-1.5 pl-3">
        <p
          className="min-w-0 flex-1 truncate text-sm text-foreground"
          title={referralLink}
        >
          {referralLink || "Your referral link isn't ready yet."}
        </p>
        <Button
          variant="ghost"
          size="sm"
          className="shrink-0 text-primary"
          disabled={disabled}
          onClick={() => copy(referralLink)}
        >
          {copied ? (
            <Check data-icon="inline-start" />
          ) : (
            <Copy data-icon="inline-start" />
          )}
          {copied ? "Copied!" : "Copy"}
        </Button>
      </div>
      {referralCode && (
        <p className="text-sm text-muted-foreground">
          Referral code:{" "}
          <span className="font-semibold text-foreground">{referralCode}</span>
        </p>
      )}
      <div className="flex flex-col gap-2">
        <p className="text-sm font-medium text-muted-foreground">Share via:</p>
        <div className="flex gap-2">
          <Button asChild className={SHARE_BUTTON} disabled={disabled}>
            <a
              href={whatsAppUrl(message)}
              target="_blank"
              rel="noreferrer"
              aria-label="Share on WhatsApp"
            >
              <MessageCircle aria-hidden />
              <span className="hidden sm:inline">WhatsApp</span>
            </a>
          </Button>
          <Button
            className={SHARE_BUTTON}
            disabled={disabled}
            onClick={shareOnMessenger}
            aria-label="Share on Messenger"
          >
            <Send aria-hidden />
            <span className="hidden sm:inline">Messenger</span>
          </Button>
          {config.shareBySms && (
            <Button asChild className={SHARE_BUTTON} disabled={disabled}>
              <a href={smsUrl(message)} aria-label="Share by text message">
                <MessageSquareText aria-hidden />
                <span className="hidden sm:inline">Message</span>
              </a>
            </Button>
          )}
        </div>
        <p role="status" className="text-xs text-muted-foreground empty:hidden">
          {notice}
        </p>
      </div>
    </section>
  );
}
