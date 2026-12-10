const FACEBOOK_APP_ID = import.meta.env.VITE_FACEBOOK_APP_ID as
  | string
  | undefined;

/** The text the Flutter app shared on WhatsApp and SMS. */
export const referralMessage = (code: string, link: string, reward: number) =>
  `🚀 Join Taskora as a Provider! Use my referral code ${code} and earn $${reward} reward after completing your first job. Sign up: ${link}`;

export const whatsAppUrl = (message: string) =>
  `https://wa.me/?text=${encodeURIComponent(message)}`;

export const smsUrl = (message: string) =>
  `sms:?body=${encodeURIComponent(message)}`;

const isMobileDevice = () =>
  /Android|iPhone|iPad|iPod/i.test(navigator.userAgent);

/**
 * Where "Messenger" goes: the app on phones, Facebook's send dialog on
 * desktop when an app id is set, otherwise `null` (copy the link and open
 * messenger.com instead).
 */
export function messengerUrl(link: string) {
  if (isMobileDevice())
    return `fb-messenger://share?link=${encodeURIComponent(link)}`;
  if (!FACEBOOK_APP_ID) return null;
  const params = new URLSearchParams({
    app_id: FACEBOOK_APP_ID,
    link,
    redirect_uri: `${window.location.origin}/`,
  });
  return `https://www.facebook.com/dialog/send?${params}`;
}
