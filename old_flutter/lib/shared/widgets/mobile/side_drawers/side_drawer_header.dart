import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/shared/providers/nav_profile_provider.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/profile_pic.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

class SideDrawerHeader extends ConsumerWidget {
  const SideDrawerHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(navProfileProvider);
    final profile = profileAsync.value;
    final user = sb.Supabase.instance.client.auth.currentUser;

    return Padding(
      padding: const EdgeInsets.only(
        left: AppDimens.lg,
        right: AppDimens.md,
        bottom: AppDimens.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.topRight,
            child: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(
                Icons.close,
                color: AppColors.error,
                size: AppDimens.iconLg,
              ),
            ),
          ),
          const SizedBox(height: AppDimens.sm),
          ProfilePic(
            imageUrl: profile?.avatarUrl ?? "",
            placeholder: (profile?.firstName ?? "Provider")[0],
            imageCircular: true,
            width: 70,
            height: 70,
          ),
          const SizedBox(height: AppDimens.md),
          Text(
            '${profile?.firstName ?? 'Provider'} ${profile?.lastName ?? 'Name'}',
            style: const TextStyle(
              fontSize: AppDimens.fontLg,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          Text(
            user?.email ?? 'N/A',
            style: const TextStyle(
              fontSize: AppDimens.fontMd,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
