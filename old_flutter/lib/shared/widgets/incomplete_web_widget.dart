import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/features/common/completeness/model/get_provider_profile_completeness_response_data.dart';
import 'package:service_marketplace_au_frontend/features/common/completeness/viewmodel/profile_provider_completeness_viewmodel.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/logged_in_nav_bar.dart';

class IncompleteWebWidget extends ConsumerStatefulWidget {
  final NavBarRole role;
  const IncompleteWebWidget({super.key, required this.role});

  @override
  ConsumerState<IncompleteWebWidget> createState() =>
      _IncompleteWebWidgetState();
}

class _IncompleteWebWidgetState extends ConsumerState<IncompleteWebWidget> {
  bool closeBanner = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(providerCompletenessViewModelProvider.notifier).refresh();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (closeBanner) return const SizedBox.shrink();
    if (widget.role == NavBarRole.admin) return const SizedBox.shrink();

    // Watch completeness provider for both Seeker and Provider roles
    final completenessAsync = ref.watch(providerCompletenessViewModelProvider);

    return completenessAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
      data: (data) {
        final _BannerInfo? bannerInfo = widget.role == NavBarRole.provider
            ? _getProviderInfo(data)
            : _getSeekerInfo(data);

        return _buildBanner(context, bannerInfo);
      },
    );
  }

  // ── Helper: Map Provider Response to Banner Info ──
  _BannerInfo? _getProviderInfo(
    GetProviderProfileCompletenessResponseData? data,
  ) {
    if (data == null || data.completed == true) return null;

    String title = "Your profile is incomplete.";
    String description =
        "Please finish setting up your account to get started.";
    String targetRoute = RouteNames.providerSettings;
    String buttonText = "Complete Profile";

    if (data.profile != "completed") {
      title = "Complete your personal profile";
      description = "Add your photo and contact details to proceed.";
      targetRoute = RouteNames.providerSettings;
      buttonText = "Edit Personal Info";
    } else if (data.workInfo != "completed") {
      title = "Update your work information";
      description = "Specify your service categories and coverage areas.";
      targetRoute = RouteNames.providerSettings;
      buttonText = "Add Work Info";
    } else if (data.professionalDetails != "completed") {
      title = "Add professional details";
      description = "Share your experience and qualifications.";
      targetRoute = RouteNames.providerSettings;
      buttonText = "Add Details";
    } else if (data.certification != "completed") {
      title = "Add certification details";
      description =
          "Add your professional certification details to verify your skills.";
      targetRoute = RouteNames.providerCertificationSetting;
      buttonText = "Add now";
    } else if (data.verification != "completed") {
      title = "Verification required";
      description = "Verify your account to build trust with customers.";
      targetRoute = RouteNames.providerSettings;
      buttonText = "Verify Now";
    } else if (data.employees != "completed") {
      title = "Add Employees";
      description = "Bring your team onboard.";
      targetRoute = RouteNames.providerSettings;
      buttonText = "Add Now";
    } else if (data.bankDetail != "completed" ||
        data.stripeAccount != "completed") {
      title = "Set up payout details";
      description = "Add bank and Stripe details to receive payments.";
      targetRoute = RouteNames.providerBankAccountSettingWeb;
      buttonText = "Set Up Payouts";
    } else if (!(data.phoneVerified ?? true)) {
      title = "Verify your phone number";
      description = "Please verify your phone number to secure your profile.";
      targetRoute = RouteNames.providerSettings;
      buttonText = "Verify Account";
    }

    return _BannerInfo(
      title: title,
      description: description,
      route: targetRoute,
      buttonText: buttonText,
    );
  }

  // ── Helper: Map Seeker Response to Banner Info ──
  _BannerInfo? _getSeekerInfo(
    GetProviderProfileCompletenessResponseData? data,
  ) {
    if (data == null || data.completed == true) return null;

    String title = "Your profile is incomplete.";
    String description =
        "Please finish setting up your account to get started.";
    String targetRoute = RouteNames.settings;
    String buttonText = "Complete Profile";

    if (data.profile != "completed") {
      title = "Complete your profile";
      description = "Add your personal details to easily book services.";
      targetRoute = RouteNames.settings;
      buttonText = "Edit Profile";
    } else if (!(data.phoneVerified ?? true)) {
      title = "Verify your phone number";
      description = "Please verify your phone number to secure your profile.";
      targetRoute = RouteNames.settings;
      buttonText = "Verify Account";
    }

    return _BannerInfo(
      title: title,
      description: description,
      route: targetRoute,
      buttonText: buttonText,
    );
  }

  // ── Render Banner Widget ──
  Widget _buildBanner(BuildContext context, _BannerInfo? info) {
    if (info == null) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.primary,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            color: Colors.white,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  info.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  info.description,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          OutlinedButton(
            onPressed: () => context.go(info.route),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: Colors.white, width: 1.5),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            child: Text(
              info.buttonText,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: 16),
          IconButton(
            onPressed: () {
              setState(() {
                closeBanner = true;
              });
            },
            icon: const Icon(Icons.close, color: Colors.white, size: 18),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }
}

class _BannerInfo {
  final String title;
  final String description;
  final String route;
  final String buttonText;

  _BannerInfo({
    required this.title,
    required this.description,
    required this.route,
    required this.buttonText,
  });
}
