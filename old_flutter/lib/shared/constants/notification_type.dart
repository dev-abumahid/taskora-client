/*

Bids
- bid_received — provider bid on a seeker's job
- bid_accepted — seeker selected a provider's bid
- bid_declined — a bid was declined

Jobs & bookings
- job_started — work started
- job_completed — job marked complete
- job_cancelled — job cancelled
- booking_confirmed — a booking was confirmed
- booking_status_changed — booking status moved

Messaging, support & warnings
- new_message — new conversation message
- support_reply — reply on a support ticket
- warning — a warning issued
- warning_received — recipient got a warning
- warning_thread_message — message in a warning thread
- report_resolved — a report was resolved

Payments & subscriptions
- card_added — a card was saved
- payment_received — payment landed (provider-facing)
- subscription_activated — subscription started
- subscription_invoice_paid — a cycle was paid
- subscription_payment_failed — a cycle's card failed (→ seeker, with pay-now link)
- subscription_ended — subscription finished/cancelled

Refunds
- refund_requested — seeker requested a refund
- refund_rejected — provider rejected the refund

Verification, payouts & certifications
- verification_submitted — provider submitted verification
- verification_reviewed — admin reviewed verification
- payout_enabled — provider payouts turned on
- payout_action_required — Stripe needs more from the provider
- certification_submitted — certification uploaded
- certification_updated — certification changed
- certification_reviewed — admin reviewed a certification

 */

abstract class NotificationType {
  // Messaging, support & warnings
  static const String newMessage = 'new_message';
  static const String supportReply = 'support_reply';
  static const String warning = 'warning';
  static const String warningReceived = 'warning_received';
  static const String warningThreadMessage = 'warning_thread_message';
  static const String reportResolved = 'report_resolved';

  // Bids
  static const String bidReceived = 'bid_received';
  static const String bidAccepted = 'bid_accepted';
  static const String bidDeclined = 'bid_declined';

  // Jobs & bookings
  static const String jobStarted = 'job_started';
  static const String jobCompleted = 'job_completed';
  static const String jobCancelled = 'job_cancelled';
  static const String bookingConfirmed = 'booking_confirmed';
  static const String bookingStatusChanged = 'booking_status_changed';

  // Payments & subscriptions
  static const String cardAdded = 'card_added';
  static const String paymentReceived = 'payment_received';
  static const String subscriptionActivated = 'subscription_activated';
  static const String subscriptionInvoicePaid = 'subscription_invoice_paid';
  static const String subscriptionPaymentFailed = 'subscription_payment_failed';
  static const String subscriptionEnded = 'subscription_ended';

  // Refunds
  static const String refundRequested = 'refund_requested';
  static const String refundRejected = 'refund_rejected';

  // Verification, payouts & certifications
  static const String verificationSubmitted = 'verification_submitted';
  static const String verificationReviewed = 'verification_reviewed';
  static const String payoutEnabled = 'payout_enabled';
  static const String payoutActionRequired = 'payout_action_required';
  static const String certificationSubmitted = 'certification_submitted';
  static const String certificationUpdated = 'certification_updated';
  static const String certificationReviewed = 'certification_reviewed';
}
