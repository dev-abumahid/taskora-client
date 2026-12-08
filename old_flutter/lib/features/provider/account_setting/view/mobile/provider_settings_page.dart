import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/common/completeness/viewmodel/profile_provider_completeness_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/provider/provider_profile/view/mobile/widget/incomplete_profile_banner.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/providers/nav_profile_provider.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/app_bars/primary_app_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/app_bars/secondary_app_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/side_drawers/provider_side_drawer.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/tiles/navigation_tile.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/profile_pic.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

class ProviderSettingsPage extends ConsumerStatefulWidget {
  const ProviderSettingsPage({super.key});

  @override
  ConsumerState<ProviderSettingsPage> createState() =>
      _ProviderSettingsPageState();
}

class _ProviderSettingsPageState extends ConsumerState<ProviderSettingsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(providerCompletenessViewModelProvider.notifier).refresh();
    });
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(navProfileProvider);
    final completenessAsync = ref.watch(providerCompletenessViewModelProvider);
    final user = sb.Supabase.instance.client.auth.currentUser;

    final isProfileComplete = completenessAsync.when(
      data: (data) => data?.profile == "completed",
      loading: () => true,
      error: (_, __) => false,
    );

    return Scaffold(
      appBar: SecondaryAppBar(
        title: "Settings",
        onBackClick: () async {
          await ref
              .read(providerCompletenessViewModelProvider.notifier)
              .refresh();
        },
      ),
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.screenHPadding,
            vertical: AppDimens.md,
          ),
          child: profileAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stackTrace) => Center(child: Text(error.toString())),
            data: (profile) {
              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IncompleteProfileBanner(
                      isProfileCompleted: isProfileComplete,
                    ),
                    const SizedBox(height: AppDimens.xl),
                    // Profile Section
                    _profileSection(
                      imageUrl: profile?.avatarUrl ?? "",
                      name:
                          '${profile?.firstName ?? 'Provider'} ${profile?.lastName ?? 'Name'}',
                      email: user?.email ?? 'N/A',
                    ),

                    const SizedBox(height: AppDimens.xl),
                    // Settings Tiles
                    NavigationTile(
                      title: 'Edit Profile',
                      onTap: () => context.push(
                        RouteNames.providerSettings +
                            RouteNames.providerProfileEdit,
                      ),
                    ),
                    NavigationTile(
                      title: 'Verification',
                      enabled: isProfileComplete,
                      onTap: () => context.push(
                        RouteNames.providerSettings +
                            RouteNames.providerVerification,
                      ),
                    ),
                    NavigationTile(
                      title: 'Certification',
                      enabled: isProfileComplete,
                      onTap: () => context.push(
                        RouteNames.providerSettings +
                            RouteNames.providerCertification,
                      ),
                    ),
                    NavigationTile(
                      title: 'Password',
                      onTap: () => context.push(
                        RouteNames.providerSettings +
                            RouteNames.providerPasswordSetting,
                      ),
                    ),
                    NavigationTile(
                      title: 'Bank Account Details',
                      enabled: isProfileComplete,
                      onTap: () => context.push(
                        RouteNames.providerSettings +
                            RouteNames.providerBankDetails,
                      ),
                    ),
                    NavigationTile(
                      title: 'Notification',
                      onTap: () => context.push(
                        RouteNames.providerSettings +
                            RouteNames.providerNotificationSettings,
                      ),
                    ),
                    NavigationTile(
                      title: 'Delete Account',
                      titleColor: AppColors.error,
                      onTap: () => context.push(RouteNames.deleteAccount),
                    ),
                    const SizedBox(height: AppDimens.xl),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _profileSection({
    required String imageUrl,
    required String name,
    required String email,
  }) {
    return Row(
      children: [
        ProfilePic(
          imageUrl: imageUrl,
          placeholder: name,
          imageCircular: true,
          width: 70,
          height: 70,
        ),
        const SizedBox(width: AppDimens.md),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name,
              style: const TextStyle(
                fontSize: AppDimens.fontXl,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              email,
              style: const TextStyle(
                fontSize: AppDimens.fontMd,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
