import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/get_stripe_status/get_stripe_status_response_data.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/viewmodel/account_settings_provider_viewmodel.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/reusable_svg_image.dart';

class ConnectStripeView extends ConsumerStatefulWidget {
  final bool isLocked;
  const ConnectStripeView({super.key, required this.isLocked});

  @override
  ConsumerState<ConnectStripeView> createState() => _ConnectStripeViewState();
}

class _ConnectStripeViewState extends ConsumerState<ConnectStripeView> {
  bool _isLoadingStatus = false;
  bool _isActionProcessing = false;
  GetStripeStatusResponseData? _stripeStatus;

  @override
  void initState() {
    super.initState();
    if (!widget.isLocked) {
      _fetchStripeStatus();
    }
  }

  @override
  void didUpdateWidget(covariant ConnectStripeView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isLocked && !widget.isLocked) {
      _fetchStripeStatus();
    }
  }

  Future<void> _fetchStripeStatus() async {
    setState(() => _isLoadingStatus = true);
    try {
      final status = await ref
          .read(accountSettingsProviderViewModelProvider.notifier)
          .getStripeStatus();
      if (mounted) {
        setState(() {
          _stripeStatus = status;
          _isLoadingStatus = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingStatus = false);
      }
    }
  }

  Future<void> _handleOnboardingConnect() async {
    if (_isActionProcessing) return;

    setState(() => _isActionProcessing = true);
    try {
      final response = await ref
          .read(accountSettingsProviderViewModelProvider.notifier)
          .postStripeOnboard();

      if (mounted && response != null) {
        if (response.message != null) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(response.message!)));
        }

        // Handle URL redirect if present in response data
        // if (response.data?['url'] != null) { await launchUrlString(response.data!['url']); }

        await _fetchStripeStatus();
      }
    } catch (error) {
      if (mounted) {
        String errorMessage = "Failed to initiate onboarding link.";
        if (error is DioException && error.response?.data != null) {
          errorMessage =
              error.response!.data['message'] as String? ?? errorMessage;
        } else {
          errorMessage = error.toString();
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isActionProcessing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = LayoutUtils.isMobileOrTablet(context);

    if (_isLoadingStatus) {
      return SizedBox(
        width: isMobile ? double.infinity : 400,
        height: 150,
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    return Container(
      width: isMobile ? double.infinity : 400,
      padding: const EdgeInsets.all(AppDimens.smMd),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppDimens.radiusSm),
        color: AppColors.surface,
      ),
      child: Container(
        padding: const EdgeInsets.all(AppDimens.smMd),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppDimens.radiusSm),
          color: const Color.fromRGBO(242, 244, 246, 0.5),
        ),
        child: _buildStateContent(),
      ),
    );
  }

  Widget _buildStateContent() {
    final state = _stripeStatus?.state ?? 'not_started';
    final disabledReason = _stripeStatus?.disabledReason;
    final requirementsDue = _stripeStatus?.requirementsDue ?? [];
    final isOnboarded = _stripeStatus?.onboarded == true || state == 'enabled';

    // 1. Fully Enabled / Onboarded
    if (isOnboarded) {
      return _StripeConnectedStatusView(
        date: _stripeStatus?.onboardingCompletedAt != null
            ? DateFormat(
                'dd/MM/yyyy',
              ).format(DateTime.parse(_stripeStatus!.onboardingCompletedAt!))
            : "Not available",
        email: _stripeStatus?.email ?? "N/A",
        isPayoutsActive: _stripeStatus?.payoutsEnabled == true,
        isChargesActive: _stripeStatus?.chargesEnabled == true,
      );
    }

    // 2. Pending Verification ("Stripe is reviewing your details. We'll notify you." — NO BUTTON)
    if (state == 'pending' ||
        disabledReason == 'requirements.pending_verification') {
      return _StripeInfoCardView(
        iconPath: "assets/icons/stripe_unlocked.svg",
        title: "Verification Pending",
        description: "Stripe is reviewing your details. We'll notify you.",
        disabledReason: disabledReason,
      );
    }

    // 3. Rejected (Terminal Case: e.g. "rejected.fraud")
    final isRejected =
        disabledReason != null && disabledReason.startsWith('rejected') ||
        (state == 'action_required' &&
            requirementsDue.isEmpty &&
            disabledReason != null);

    if (isRejected) {
      return _StripeInfoCardView(
        iconPath: "assets/icons/stripe_locked.svg",
        title: "Account Restricted",
        description:
            "Your Stripe account has been disabled. There are no pending requirements you can submit directly. Please contact support.",
        disabledReason: disabledReason,
      );
    }

    // 4. Action Required (Past due documents / Missing external account)
    if (state == 'action_required') {
      final isPartiallyEnabled =
          _stripeStatus?.chargesEnabled == true ||
          _stripeStatus?.payoutsEnabled == true;

      return _StripeOnboardingView(
        isLocked: widget.isLocked,
        isProcessing: _isActionProcessing,
        title: "Verification Needed",
        description: isPartiallyEnabled
            ? "Your account is partially active. Additional account or payout details are required to complete setup."
            : "Verification required. Please complete all pending requirements to activate your account.",
        buttonLabel: "",
        disabledReason: disabledReason,
        requirementsDue: requirementsDue,
      );
    }

    // 5. Default / Not Started
    return _StripeOnboardingView(
      isLocked: widget.isLocked,
      isProcessing: _isActionProcessing,
      onConnectPressed: _handleOnboardingConnect,
      title: widget.isLocked ? "Stripe Connection Locked" : "Ready to Sync",
      description: widget.isLocked
          ? "Please complete your profile, bank details and verification steps to enable Stripe connection."
          : "Connect your institutional bank account through our secure Stripe portal. Your credentials are encrypted and never stored on our servers.",
      buttonLabel: "Connect to Stripe",
      disabledReason: disabledReason,
      requirementsDue: requirementsDue,
    );
  }
}

// ==========================================
// Reusable Component 1: Interactive Onboarding / Action View
// ==========================================
class _StripeOnboardingView extends StatelessWidget {
  final bool isLocked;
  final bool isProcessing;
  final VoidCallback? onConnectPressed;
  final String title;
  final String description;
  final String buttonLabel;
  final String? disabledReason;
  final List<String> requirementsDue;

  const _StripeOnboardingView({
    required this.isLocked,
    required this.isProcessing,
    this.onConnectPressed,
    required this.title,
    required this.description,
    required this.buttonLabel,
    this.disabledReason,
    this.requirementsDue = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: AppDimens.sm,
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ReusableSvgImage(
          assetPath: isLocked
              ? "assets/icons/stripe_locked.svg"
              : "assets/icons/stripe_unlocked.svg",
        ),
        const SizedBox(height: AppDimens.xs),
        Text(
          title,
          style: const TextStyle(
            color: Color.fromRGBO(67, 70, 83, 1),
            fontSize: AppDimens.fontMd,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          description,
          style: const TextStyle(
            color: Color.fromRGBO(67, 70, 83, 1),
            fontSize: AppDimens.fontSm,
          ),
          textAlign: TextAlign.center,
          softWrap: true,
        ),

        // Display disabledReason banner if present
        if (disabledReason != null && disabledReason!.isNotEmpty)
          _DisabledReasonBanner(reason: disabledReason!),

        // Display requirementsDue list if items exist
        if (requirementsDue.isNotEmpty)
          _RequirementsList(requirements: requirementsDue),

        const SizedBox(height: AppDimens.sm),
        if (onConnectPressed != null)
          PrimaryButton(
            width: 230,
            height: 40,
            label: buttonLabel,
            isLoading: isProcessing,
            color: isLocked ? Colors.grey : AppColors.primary,
            onPressed: isLocked ? () {} : onConnectPressed,
            postIcon: Icons.arrow_forward,
          ),
      ],
    );
  }
}

// ==========================================
// Reusable Component 2: Read-Only Info View (Pending / Rejected)
// ==========================================
class _StripeInfoCardView extends StatelessWidget {
  final String iconPath;
  final String title;
  final String description;
  final String? disabledReason;

  const _StripeInfoCardView({
    required this.iconPath,
    required this.title,
    required this.description,
    this.disabledReason,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: AppDimens.sm,
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ReusableSvgImage(assetPath: iconPath),
        const SizedBox(height: AppDimens.xs),
        Text(
          title,
          style: TextStyle(
            color: const Color.fromRGBO(67, 70, 83, 1),
            fontSize: AppDimens.fontMd,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          description,
          style: const TextStyle(
            color: Color.fromRGBO(67, 70, 83, 1),
            fontSize: AppDimens.fontSm,
          ),
          textAlign: TextAlign.center,
          softWrap: true,
        ),

        // Display disabledReason banner if present
        if (disabledReason != null && disabledReason!.isNotEmpty)
          _DisabledReasonBanner(reason: disabledReason!),
      ],
    );
  }
}

// ==========================================
// Reusable Component 3: Disabled Reason Banner
// ==========================================
class _DisabledReasonBanner extends StatelessWidget {
  final String reason;

  const _DisabledReasonBanner({required this.reason});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.sm,
        vertical: AppDimens.xs,
      ),
      decoration: BoxDecoration(
        color: Colors.amber.shade50,
        borderRadius: BorderRadius.circular(AppDimens.radiusSm),
        border: Border.all(color: Colors.amber.shade300),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.info_outline, size: 16, color: Colors.amber.shade900),
          const SizedBox(width: AppDimens.xs),
          Expanded(
            child: Text(
              "Reason: $reason",
              style: TextStyle(
                fontSize: AppDimens.fontSm,
                color: Colors.amber.shade900,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// Reusable Component 4: Requirements Due List
// ==========================================
class _RequirementsList extends StatelessWidget {
  final List<String> requirements;

  const _RequirementsList({required this.requirements});

  // Humanizes raw requirement keys (e.g., "individual.id_number" -> "Individual ID Number")
  String _formatRequirementKey(String key) {
    return key
        .replaceAll('.', ' ')
        .replaceAll('_', ' ')
        .split(' ')
        .map(
          (word) => word.isNotEmpty
              ? '${word[0].toUpperCase()}${word.substring(1)}'
              : '',
        )
        .join(' ');
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimens.sm),
      decoration: BoxDecoration(
        color: const Color.fromRGBO(255, 248, 230, 1),
        borderRadius: BorderRadius.circular(AppDimens.radiusSm),
        border: Border.all(color: const Color.fromRGBO(235, 210, 150, 1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            "Requirements Due:",
            style: TextStyle(
              fontSize: AppDimens.fontSm,
              fontWeight: FontWeight.w600,
              color: Color.fromRGBO(120, 80, 0, 1),
            ),
          ),
          const SizedBox(height: 4),
          ...requirements.map(
            (req) => Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Row(
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 14,
                    color: Color.fromRGBO(180, 110, 0, 1),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _formatRequirementKey(req),
                      style: const TextStyle(
                        fontSize: AppDimens.fontSm,
                        color: Color.fromRGBO(80, 60, 20, 1),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// Reusable Component 5: Connected Status View
// ==========================================
class _StripeConnectedStatusView extends StatelessWidget {
  final String date;
  final String email;
  final bool isPayoutsActive;
  final bool isChargesActive;

  const _StripeConnectedStatusView({
    required this.date,
    required this.email,
    required this.isPayoutsActive,
    required this.isChargesActive,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppDimens.md,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          spacing: AppDimens.md,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ReusableSvgImage(
              assetPath: "assets/icons/stripe_money_status.svg",
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Connected to Stripe",
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: AppDimens.fontMd,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  "Email: $email",
                  style: const TextStyle(
                    fontSize: AppDimens.fontSm,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  "Date: $date",
                  style: const TextStyle(
                    fontSize: AppDimens.fontSm,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
        Row(
          spacing: AppDimens.sm,
          children: [
            Expanded(
              child: _StatusIndicatorBadge(
                label: isPayoutsActive ? "Payouts: Active" : "Payouts: Pending",
                indicatorColor: isPayoutsActive ? Colors.green : Colors.orange,
              ),
            ),
            Expanded(
              child: _StatusIndicatorBadge(
                label: isChargesActive ? "Charges: Active" : "Charges: Pending",
                indicatorColor: isChargesActive ? Colors.green : Colors.orange,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ==========================================
// Reusable Component 6: Status Indicator Badge
// ==========================================
class _StatusIndicatorBadge extends StatelessWidget {
  final String label;
  final Color indicatorColor;

  const _StatusIndicatorBadge({
    required this.label,
    this.indicatorColor = Colors.green,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.smMd,
        vertical: AppDimens.sm,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppDimens.radiusSm),
        color: const Color.fromRGBO(242, 244, 246, 1),
        border: Border.all(color: const Color.fromRGBO(195, 198, 214, 1)),
      ),
      child: Row(
        spacing: AppDimens.sm,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: indicatorColor,
              shape: BoxShape.circle,
            ),
          ),
          Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
        ],
      ),
    );
  }
}
