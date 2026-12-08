import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/features/common/completeness/viewmodel/profile_provider_completeness_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/provider/provider_profile/view/mobile/tab_view/add_employee_tab_view.dart';
import 'package:service_marketplace_au_frontend/features/provider/provider_profile/view/mobile/tab_view/personal_info_tab_view.dart';
import 'package:service_marketplace_au_frontend/features/provider/provider_profile/view/mobile/tab_view/professional_details_tab_view.dart';
import 'package:service_marketplace_au_frontend/features/provider/provider_profile/view/mobile/tab_view/work_info_tab_view.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/app_bars/secondary_app_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/tab_bars/custom_tab_view.dart';

class ProviderProfileEditPage extends ConsumerStatefulWidget {
  const ProviderProfileEditPage({super.key});

  @override
  ConsumerState<ProviderProfileEditPage> createState() =>
      _ProviderProfileEditPageState();
}

class _ProviderProfileEditPageState
    extends ConsumerState<ProviderProfileEditPage> {
  @override
  Widget build(BuildContext context) {
    final completenessAsync = ref.watch(providerCompletenessViewModelProvider);

    final isProfileComplete = completenessAsync.when(
      data: (completenessData) => completenessData?.profile == "completed",
      loading: () => false,
      error: (_, __) => false,
    );

    return Scaffold(
      appBar: const SecondaryAppBar(title: "Edit Profile"),
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SizedBox(
          width: double.infinity,
          height: double.infinity,
          child: CustomTabView(
            tabs: const ["Personal", "Professional", "Work", "Employee"],
            pages: [
              PersonalInfoTabView(
                onSuccess: () {
                  ref
                      .read(providerCompletenessViewModelProvider.notifier)
                      .refresh();
                },
              ),
              guardScreen(
                isProfileComplete: isProfileComplete,
                child: ProfessionalDetailsTabView(
                  isProfileComplete: isProfileComplete,
                ),
              ),
              guardScreen(
                isProfileComplete: isProfileComplete,
                child: WorkInfoTabView(isProfileComplete: isProfileComplete),
              ),
              guardScreen(
                isProfileComplete: isProfileComplete,
                child: AddEmployeeTabView(isProfileComplete: isProfileComplete),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget guardScreen({required bool isProfileComplete, required Widget child}) {
  if (!isProfileComplete) {
    return Center(child: Text("Complete your profile first"));
  }

  return child;
}
