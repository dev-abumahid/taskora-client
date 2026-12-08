import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/chat/view/mobile/tab_view/general_message_tab_view.dart';
import 'package:service_marketplace_au_frontend/features/chat/view/mobile/tab_view/support_message_tab_view.dart';
import 'package:service_marketplace_au_frontend/features/chat/view/mobile/tab_view/warning_message_tab_view.dart';
import 'package:service_marketplace_au_frontend/features/common/completeness/viewmodel/profile_provider_completeness_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/tab_bars/custom_tab_view.dart';

class MessagePage extends ConsumerStatefulWidget {
  const MessagePage({super.key});

  @override
  ConsumerState<MessagePage> createState() => _MessagePageState();
}

class _MessagePageState extends ConsumerState<MessagePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(providerCompletenessViewModelProvider.notifier).refresh();
    });
  }

  @override
  Widget build(BuildContext context) {
    final completenessAsync = ref.watch(providerCompletenessViewModelProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Messages')),
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: completenessAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(child: Text("Error: $error")),
          data: (completenessData) {
            final isProfileComplete = completenessData?.profile == "completed";

            // Show blocked centered text when profile is NOT complete
            if (!isProfileComplete) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(AppDimens.lg),
                  child: Text(
                    "Please complete your profile to access messages.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: AppDimens.fontMd,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              );
            }

            // Show full content when profile IS complete
            return SizedBox(
              width: double.infinity,
              height: double.infinity,
              child: CustomTabView(
                tabs: const ["General", "Warning", "Support"],
                pages: const [
                  GeneralMessageTabView(),
                  WarningMessageTabView(),
                  SupportMessageTabView(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
