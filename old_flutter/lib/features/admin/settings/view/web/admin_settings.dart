import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/view/web/widget/notification_tab_view.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/view/web/widget/password_tab_view.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/page_bar.dart';

class AdminSettingPage extends ConsumerWidget {
  const AdminSettingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.all(AppDimens.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppDimens.xl,
        children: [
          PageBar(title: "Settings"),
          const _SettingsTabs(),
        ],
      ),
    );
  }
}

class _SettingsTabs extends StatelessWidget {
  const _SettingsTabs();

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                color: const Color.fromRGBO(235, 240, 250, 1),
                borderRadius: BorderRadius.circular(AppDimens.radiusMd),
              ),
              child: TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                labelPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: AppDimens.xs,
                ),
                indicatorColor: AppColors.primary,
                indicatorSize: TabBarIndicatorSize.tab,
                labelStyle: const TextStyle(
                  fontSize: AppDimens.fontLg,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF0E0E0E),
                ),
                unselectedLabelStyle: const TextStyle(
                  color: Color(0xFF0E0E0E),
                  fontSize: AppDimens.fontLg,
                  fontWeight: FontWeight.w500,
                ),
                tabs: const [
                  _Tab(title: 'Password'),
                  _Tab(title: 'Notifications'),
                ],
              ),
            ),
            const SizedBox(height: AppDimens.lg),
            const Expanded(
              child: Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: 780,
                  child: TabBarView(
                    children: [PasswordTabView(), NotificationTabView()],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  final String title;

  const _Tab({required this.title});

  @override
  Widget build(BuildContext context) {
    return Tab(child: Text(title));
  }
}
