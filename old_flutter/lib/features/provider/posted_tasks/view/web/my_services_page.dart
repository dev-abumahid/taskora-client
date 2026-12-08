import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/provider/posted_tasks/view/web/tasks_status_view_page.dart';
import 'package:service_marketplace_au_frontend/features/provider/posted_tasks/viewmodel/my_services_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/page_bar.dart';

class MyServicePage extends StatelessWidget {
  const MyServicePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppDimens.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppDimens.xl,
        children: [
          PageBar(title: "My Services"),
          const Expanded(child: _MyServicesTabbedContent()),
        ],
      ),
    );
  }
}

class _MyServicesTabbedContent extends ConsumerWidget {
  const _MyServicesTabbedContent();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final serviceCounts = ref.watch(myServiceCountsProvider);

    return DefaultTabController(
      length: 4,
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFEBF0FA),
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
              tabs: [
                _TabWithNumber(
                  title: 'To Do',
                  number: serviceCounts.maybeWhen(
                    data: (d) => d.data.toDo,
                    orElse: () => 0,
                  ),
                ),
                _TabWithNumber(
                  title: 'In Progress',
                  number: serviceCounts.maybeWhen(
                    data: (d) => d.data.inProgress,
                    orElse: () => 0,
                  ),
                ),
                _TabWithNumber(
                  title: 'Completed',
                  number: serviceCounts.maybeWhen(
                    data: (d) => d.data.completed,
                    orElse: () => 0,
                  ),
                ),
                _TabWithNumber(
                  title: 'Cancelled',
                  number: serviceCounts.maybeWhen(
                    data: (d) => d.data.cancelled,
                    orElse: () => 0,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppDimens.lg),
          const Expanded(
            child: TabBarView(
              children: [
                TasksStatusViewPage(status: "to_do"),
                TasksStatusViewPage(status: "in_progress"),
                TasksStatusViewPage(status: "completed"),
                TasksStatusViewPage(status: "cancelled"),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TabWithNumber extends StatelessWidget {
  final String title;
  final int number;

  const _TabWithNumber({required this.title, required this.number});

  @override
  Widget build(BuildContext context) {
    return Tab(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppDimens.md,
        children: [
          Text(title),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.md,
              vertical: 5,
            ),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(AppDimens.radiusXl * 2),
            ),
            child: Text(
              number.toString(),
              style: TextStyle(
                color: Colors.white,
                fontSize: AppDimens.fontMd,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
