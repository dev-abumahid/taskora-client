import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/seeker/posted_tasks/model/get_rs_counts/get_rs_counts_response_data.dart';
import 'package:service_marketplace_au_frontend/features/seeker/posted_tasks/view/web/services_listview_page.dart';
import 'package:service_marketplace_au_frontend/features/seeker/posted_tasks/viewmodel/requested_services_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/page_bar.dart';

class PostedTaskPage extends ConsumerWidget {
  const PostedTaskPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final countsAsync = ref.watch(requestedServicesCountsProvider);
    return Padding(
      padding: const EdgeInsets.all(AppDimens.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppDimens.xl,
        children: [
          PageBar(title: "Requested Services"),
          Expanded(
            child: countsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) =>
                  Center(child: Text("Error fetching status updates: $err")),
              data: (response) {
                final counts = response.data;
                return _PostedTaskContent(counts: counts);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _PostedTaskContent extends StatelessWidget {
  final GetRsCountsResponseData? counts;
  const _PostedTaskContent({this.counts});

  @override
  Widget build(BuildContext context) {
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
                  title: 'Requested',
                  number: counts?.requested ?? 0,
                ),
                _TabWithNumber(
                  title: 'In Progress',
                  number: counts?.inProgress ?? 0,
                ),
                _TabWithNumber(
                  title: 'Completed',
                  number: counts?.completed ?? 0,
                ),
                _TabWithNumber(
                  title: 'Cancelled',
                  number: counts?.cancelled ?? 0,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppDimens.lg),
          const Expanded(
            child: TabBarView(
              physics: NeverScrollableScrollPhysics(),
              children: [
                ServiceListViewPage(status: "requested"),
                ServiceListViewPage(status: "in_progress"),
                ServiceListViewPage(status: "completed"),
                ServiceListViewPage(status: "cancelled"),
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
