import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/provider/verification/model/verification_case.dart';
import 'package:service_marketplace_au_frontend/features/provider/verification/viewmodel/verification_viewmodel.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/app_bars/secondary_app_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/verification_status_notice.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/tiles/navigation_tile.dart';

class ProviderVerificationPage extends ConsumerStatefulWidget {
  const ProviderVerificationPage({super.key});

  @override
  ConsumerState<ProviderVerificationPage> createState() =>
      _ProviderVerificationPageState();
}

class _ProviderVerificationPageState
    extends ConsumerState<ProviderVerificationPage> {
  final _isLoading = ValueNotifier<bool>(true);
  VerificationCase? _case;

  @override
  void initState() {
    super.initState();
    _loadCase();
  }

  Future<void> _loadCase() async {
    _isLoading.value = true;
    final result = await ref
        .read(verificationViewModelProvider.notifier)
        .getCase();
    if (mounted) {
      _case = result;
      _isLoading.value = false;
    }
  }

  @override
  void dispose() {
    _isLoading.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const SecondaryAppBar(title: 'Verification'),
      body: SafeArea(
        child: ValueListenableBuilder<bool>(
          valueListenable: _isLoading,
          builder: (context, isLoading, child) {
            if (isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            final status = _case?.status ?? 'pending';
            String title;
            String message;

            switch (status) {
              case 'approved':
                title = 'Verification Successful';
                message =
                    'Your account has been fully verified. You can now start accepting jobs.';
                break;
              case 'rejected':
                title = 'Verification Failed';
                message =
                    'Some details couldn\'t be verified. Please review the steps below.';
                break;
              case 'submitted':
              case 'under_review':
                title = 'Verification Under Review';
                message =
                    'Your application is being reviewed. We\'ll notify you once it\'s completed.';
                break;
              default:
                title = 'Verification Pending';
                message =
                    'Please complete all the verification steps below to activate your account.';
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimens.screenHPadding,
                vertical: AppDimens.lg,
              ),
              child: Column(
                children: [
                  VerificationStatusNotice(
                    title: title,
                    message: message,
                    status: status,
                  ),
                  const SizedBox(height: AppDimens.sm),
                  NavigationTile(
                    title: 'Step 1 : Business Details',
                    onTap: () => context.push(
                      RouteNames.providerSettings +
                          RouteNames.providerVerification +
                          RouteNames.providerBusinessVerify,
                    ),
                  ),
                  NavigationTile(
                    title: 'Step 2 : Identity',
                    onTap: () => context.push(
                      RouteNames.providerSettings +
                          RouteNames.providerVerification +
                          RouteNames.providerIdentityVerify,
                    ),
                  ),
                  NavigationTile(
                    title: 'Step 3 : Real time selfie',
                    onTap: () => context.push(
                      RouteNames.providerSettings +
                          RouteNames.providerVerification +
                          RouteNames.providerSelfieVerify,
                    ),
                  ),
                  NavigationTile(
                    title: 'Step 4 : Right to Work Check',
                    onTap: () => context.push(
                      RouteNames.providerSettings +
                          RouteNames.providerVerification +
                          RouteNames.providerWorkVerify,
                    ),
                  ),
                  NavigationTile(
                    title: 'Step 5 : Police check',
                    onTap: () => context.push(
                      RouteNames.providerSettings +
                          RouteNames.providerVerification +
                          RouteNames.providerPoliceVerify,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
