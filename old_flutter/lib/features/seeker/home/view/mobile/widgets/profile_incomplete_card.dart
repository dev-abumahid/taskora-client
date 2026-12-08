import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

import '../../../../../../app/theme/app_colors.dart';
import '../../../viewmodel/profile_completeness_state.dart';
import '../../../viewmodel/profile_completeness_view_model.dart';

class ProfileIncompleteCard extends ConsumerStatefulWidget {
  final VoidCallback onTap;

  const ProfileIncompleteCard({super.key, required this.onTap});

  @override
  ConsumerState<ProfileIncompleteCard> createState() =>
      _ProfileIncompleteCardState();
}

class _ProfileIncompleteCardState extends ConsumerState<ProfileIncompleteCard> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await ref
          .read(profileCompletenessProvider.notifier)
          .fetchProfileCompleteness();
    });
  }

  ({String title, String description, String buttonLabel}) _resolveCopy(
    ProfileCompletenessState state,
  ) {
    if (!state.isProfileStepDone) {
      return (
        title: 'Profile Incomplete',
        description: 'Please complete your profile to unlock all features.',
        buttonLabel: 'Complete Profile',
      );
    }
    if (!state.isPhoneVerified) {
      return (
        title: 'Verify Your Phone',
        description:
            'Please verify your phone number to unlock all features.',
        buttonLabel: 'Verify Phone',
      );
    }
    return (
      title: 'Profile Incomplete',
      description: 'Please finish setting up your profile to unlock all features.',
      buttonLabel: 'Complete Profile',
    );
  }

  @override
  Widget build(BuildContext context) {
    final profileCompleteness = ref.watch(profileCompletenessProvider);
    final state = profileCompleteness.value;
    final showCard = state != null && state.shouldShowCard;

    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: showCard ? _buildCard(context, state) : const SizedBox.shrink(),
    );
  }

  Widget _buildCard(BuildContext context, ProfileCompletenessState state) {
    final copy = _resolveCopy(state);

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimens.radiusXl),
        side: const BorderSide(color: AppColors.divider, width: 1),
      ),
      margin: const EdgeInsets.symmetric(horizontal: AppDimens.md),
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
                    copy.title,
                    style: const TextStyle(
                      fontSize: AppDimens.fontLg,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    ref.read(profileCompletenessProvider.notifier).dismissCard();
                  },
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
                copy.description,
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
                label: copy.buttonLabel,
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
}
