const FACEBOOK_APP_ID = import.meta.env.VITE_FACEBOOK_APP_ID as
  | string
  | undefined;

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
