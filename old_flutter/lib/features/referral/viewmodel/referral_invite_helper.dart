import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/core/config/app_env.dart';
import 'package:service_marketplace_au_frontend/features/referral/data/referral_repository.dart';
import 'package:service_marketplace_au_frontend/features/referral/model/referral_summary_models.dart';
import 'package:url_launcher/url_launcher.dart';

class ReferralInviteResult {
  final bool success;
  final String? errorMessage;

  const ReferralInviteResult({required this.success, this.errorMessage});
}

/// Shared email invite validation, message composition, API execution, and feedback.
class ReferralInviteHelper {
  ReferralInviteHelper._();

  static final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? validateEmail(String email) {
    final trimmed = email.trim();
    if (trimmed.isEmpty) {
      return "Please enter your friend's email";
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  /// Returns the trimmed personal note when provided, or null when empty
  /// so the backend supplies its default invitation message and referral link.
  static String? buildInviteMessage(String personalNote) {
    final note = personalNote.trim();
    return note.isEmpty ? null : note;
  }

  static Future<ReferralInviteResult> sendInvite({
    required BuildContext context,
    required WidgetRef ref,
    required String email,
    required String personalNote,
  }) async {
    final trimmedEmail = email.trim();
    final validationError = validateEmail(trimmedEmail);
    if (validationError != null) {
      showFeedbackSnackBar(context, validationError, isError: true);
      return ReferralInviteResult(
        success: false,
        errorMessage: validationError,
      );
    }

    final noteMessage = buildInviteMessage(personalNote);

    final response = await ref
        .read(referralRepositoryProvider)
        .sendReferralInvite(email: trimmedEmail, message: noteMessage);

    if (!context.mounted) {
      return ReferralInviteResult(
        success: response.success,
        errorMessage: response.success ? null : response.message,
      );
    }

    if (response.success) {
      final successText = response.message.isNotEmpty
          ? response.message
          : 'Referral invitation sent successfully';
      showFeedbackSnackBar(context, successText, isError: false);
      return const ReferralInviteResult(success: true);
    }

    final errorText = response.message.isNotEmpty
        ? response.message
        : 'Failed to send referral invitation';
    showFeedbackSnackBar(context, errorText, isError: true);
    return ReferralInviteResult(success: false, errorMessage: errorText);
  }

  /// Shares a referral link via Facebook Messenger:
  /// - Desktop web: opens Facebook Send Dialog using [AppEnv.facebookAppId]
  /// - Mobile web / native: tries `fb-messenger://` first
  /// - Fallback: copies the link and opens `https://www.messenger.com/`
  static Future<void> shareViaMessenger({
    required BuildContext context,
    required String referralLink,
  }) async {
    final normalizedLink = formatReferralLinkWithHash(referralLink.trim());
    final encodedLink = Uri.encodeComponent(normalizedLink);
    final isMobilePlatform =
        defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;

    if (!kIsWeb || isMobilePlatform) {
      final appUri = Uri.parse('fb-messenger://share?link=$encodedLink');
      if (await canLaunchUrl(appUri) &&
          await launchUrl(appUri, mode: LaunchMode.externalApplication)) {
        return;
      }
    }

    final fbAppId = AppEnv.facebookAppId.trim();
    if (kIsWeb && fbAppId.isNotEmpty && !isMobilePlatform) {
      final sendDialogUri = Uri.https('www.facebook.com', '/dialog/send', {
        'app_id': fbAppId,
        'link': normalizedLink,
        'redirect_uri': AppEnv.facebookRedirectUri,
      });
      if (await canLaunchUrl(sendDialogUri) &&
          await launchUrl(sendDialogUri, mode: LaunchMode.externalApplication)) {
        return;
      }
    }

    await Clipboard.setData(ClipboardData(text: normalizedLink));
    final messengerWebUri = Uri.parse('https://www.messenger.com/');
    final openedWeb = await canLaunchUrl(messengerWebUri) &&
        await launchUrl(messengerWebUri, mode: LaunchMode.externalApplication);

    if (!context.mounted) return;
    showFeedbackSnackBar(
      context,
      openedWeb
          ? 'Link copied! Paste it in Messenger to share.'
          : 'Link copied to clipboard!',
      isError: false,
    );
  }

  static Widget buildAutoLinkInfoNote() {
    return const Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: 1.5),
          child: Icon(
            Icons.info_outline_rounded,
            size: 13,
            color: AppColors.textSecondary,
          ),
        ),
        SizedBox(width: 6),
        Expanded(
          child: Text(
            'Your referral link will be included automatically — no need to add it manually. Please complete your profile before sending an email.',
            style: TextStyle(
              fontSize: 11.5,
              color: AppColors.textSecondary,
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }

  static Widget buildErrorBanner(String? errorMessage) {
    if (errorMessage == null || errorMessage.trim().isEmpty) {
      return const SizedBox.shrink();
    }
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFFECACA)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 16,
            color: AppColors.error,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              errorMessage,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.error,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static void showFeedbackSnackBar(
    BuildContext context,
    String message, {
    required bool isError,
  }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.error : AppColors.success,
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: isError ? 4 : 3),
      ),
    );
  }
}
