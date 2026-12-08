import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/services/storage_service.dart';
import 'package:service_marketplace_au_frontend/features/common/completeness/model/get_provider_profile_completeness_response_data.dart';
import 'package:service_marketplace_au_frontend/features/common/completeness/viewmodel/profile_provider_completeness_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/constants/profile_status.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

import '../../../../../../app/theme/app_colors.dart';

class ProviderCompleteCardIncompleteProfile extends ConsumerStatefulWidget {
  final VoidCallback onTap;

  const ProviderCompleteCardIncompleteProfile({super.key, required this.onTap});

  @override
  ConsumerState<ProviderCompleteCardIncompleteProfile> createState() =>
      _ProviderCompleteCardIncompleteProfileState();
}

class _ProviderCompleteCardIncompleteProfileState
    extends ConsumerState<ProviderCompleteCardIncompleteProfile> {
  static const String _cardScope = 'provider';

  bool _snoozeChecked = false;
  bool _isDismissed = false;

  @override
  void initState() {
    super.initState();
    _loadSnoozeState();
    Future.microtask(() {
      if (!mounted) return;
      ref.read(providerCompletenessViewModelProvider.notifier).refresh();
    });
  }

  Future<void> _loadSnoozeState() async {
    final isSnoozed = await StorageService.isProfileIncompleteCardSnoozed(
      cardType: _cardScope,
    );
    if (!mounted) return;
    setState(() {
      _isDismissed = isSnoozed;
      _snoozeChecked = true;
    });
  }

  Future<void> _handleDismiss() async {
    setState(() => _isDismissed = true);
    await StorageService.dismissProfileIncompleteCard(cardType: _cardScope);
  }

  bool _isProviderComplete(GetProviderProfileCompletenessResponseData? data) {
    if (data == null) return true;
    if (data.completed != null) return data.completed!;
    return data.profile == ProfileStatus.completed &&
        data.workInfo == ProfileStatus.completed &&
        data.professionalDetails == ProfileStatus.completed &&
        data.verification == ProfileStatus.completed &&
        data.certification == ProfileStatus.completed &&
        data.employees == ProfileStatus.completed &&
        data.bankDetail == ProfileStatus.completed &&
        data.stripeAccount == ProfileStatus.completed &&
        (data.phoneVerified ?? true);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<GetProviderProfileCompletenessResponseData?>>(
      providerCompletenessViewModelProvider,
      (_, next) async {
        final data = next.value;
        if (data == null) return;
        if (_isProviderComplete(data)) {
          await StorageService.clearProfileIncompleteDismissal(
            cardType: _cardScope,
          );
          if (!mounted) return;
          if (_isDismissed) {
            setState(() => _isDismissed = false);
          }
        } else {
          await _loadSnoozeState();
        }
      },
    );

    final providerData = ref
        .watch(providerCompletenessViewModelProvider)
        .value;
    final showCard =
        _snoozeChecked &&
        providerData != null &&
        !_isProviderComplete(providerData) &&
        !_isDismissed;

    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: showCard
          ? _buildCard(context, providerData)
          : const SizedBox.shrink(),
    );
  }

  Widget _buildCard(
    BuildContext context,
    GetProviderProfileCompletenessResponseData providerData,
  ) {
    final cardDetails = _getCardDetails(providerData);

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimens.radiusXl),
        side: const BorderSide(color: AppColors.divider, width: 1),
      ),
      margin: const EdgeInsets.fromLTRB(
        AppDimens.md,
        0,
        AppDimens.md,
        AppDimens.smMd,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppDimens.md,
          AppDimens.smMd,
          AppDimens.sm,
          AppDimens.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    cardDetails.title,
                    style: const TextStyle(
                      fontSize: AppDimens.fontLg,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _handleDismiss,
                  icon: const Icon(
                    Icons.close_rounded,
                    size: AppDimens.iconMd,
                    color: AppColors.textSecondary,
                  ),
                  tooltip: 'Dismiss',
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 36,
                    minHeight: 36,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimens.xs),
            Padding(
              padding: const EdgeInsets.only(right: AppDimens.sm),
              child: Text(
                cardDetails.description,
                style: const TextStyle(
                  fontSize: AppDimens.fontSmMd,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            const SizedBox(height: AppDimens.smMd),
            Padding(
              padding: const EdgeInsets.only(right: AppDimens.sm),
              child: PrimaryButton(
                label: cardDetails.buttonText,
                onPressed: widget.onTap,
                color: AppColors.primary,
                fontSize: AppDimens.fontMdLg,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.md,
                  vertical: AppDimens.sm,
                ),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ],
        ),
      ),
    );
  }

  _CardDetails _getCardDetails(
    GetProviderProfileCompletenessResponseData data,
  ) {
    if (data.profile != ProfileStatus.completed) {
      return _CardDetails(
        title: "Complete Your Personal Profile",
        description: "Add your photo and contact details to proceed.",
        buttonText: "Edit Personal Info",
      );
    } else if (data.workInfo != ProfileStatus.completed) {
      return _CardDetails(
        title: "Update Work Information",
        description: "Specify your service categories and coverage areas.",
        buttonText: "Add Work Info",
      );
    } else if (data.professionalDetails != ProfileStatus.completed) {
      return _CardDetails(
        title: "Add Professional Details",
        description: "Share your experience and qualifications.",
        buttonText: "Add Details",
      );
    } else if (data.verification != ProfileStatus.completed) {
      return _CardDetails(
        title: "Verification Required",
        description: "Verify your account to build trust with customers.",
        buttonText: "Verify Now",
      );
    } else if (data.certification != ProfileStatus.completed) {
      return _CardDetails(
        title: "Certification Required",
        description:
            "Add your professional certification details to verify your skills.",
        buttonText: "Add Now",
      );
    } else if (data.employees != ProfileStatus.completed) {
      return _CardDetails(
        title: "Add Employees",
        description: "Bring your team onboard.",
        buttonText: "Add Now",
      );
    } else if (data.bankDetail != ProfileStatus.completed ||
        data.stripeAccount != ProfileStatus.completed) {
      return _CardDetails(
        title: "Set Up Payout Details",
        description: "Add bank and Stripe details to receive payments.",
        buttonText: "Set Up Payouts",
      );
    } else if (!(data.phoneVerified ?? true)) {
      return _CardDetails(
        title: "Verify Your Phone Number",
        description: "Please verify your phone number to secure your profile.",
        buttonText: "Verify Account",
      );
    }

    return _CardDetails(
      title: "Profile Incomplete",
      description: "Please complete your profile to unlock all features.",
      buttonText: "Complete Profile",
    );
  }
}

class _CardDetails {
  final String title;
  final String description;
  final String buttonText;

  _CardDetails({
    required this.title,
    required this.description,
    required this.buttonText,
  });
}
