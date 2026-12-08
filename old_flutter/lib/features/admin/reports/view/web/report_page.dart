import 'dart:typed_data';
import 'dart:html' as html;

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/model/get_wt_message_export/get_wt_message_export_request_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/reports/viewmodel/report_repository.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/view/web/widget/pagination_controller_widget.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/page_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/profile_pic.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_combo_box.dart';
import 'package:service_marketplace_au_frontend/features/admin/reports/viewmodel/report_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/view/web/widget/app_data_table.dart';
import 'package:service_marketplace_au_frontend/features/admin/reports/view/web/dialog/admin_report_detail.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/status_widget.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/reusable_svg_image.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/viewmodel/admin_conversation_viewmodel.dart';

class ReportPage extends ConsumerStatefulWidget {
  const ReportPage({super.key});

  @override
  ConsumerState<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends ConsumerState<ReportPage> {
  int _selectedTabIndex = 0;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(adminWarningThreadsConversationViewModelProvider.notifier)
          .refresh();
      ref.read(reportPageViewModelProvider.notifier).resetFilters();
    });
  }

  @override
  Widget build(BuildContext context) {
    final reportsAsyncValue = ref.watch(reportPageViewModelProvider);
    final currentTabStr = _selectedTabIndex == 0 ? 'pending' : 'processed';
    return Padding(
      padding: const EdgeInsets.all(AppDimens.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppDimens.md,
        children: [
          PageBar(title: "Report"),
          _ReportCheckList(),

          _ReportFilterBox(
            onTabChanged: (index) {
              setState(() {
                _selectedTabIndex = index;
              });
            },
          ),
          _ReportTable(currentTab: currentTabStr),
          reportsAsyncValue.when(
            data: (reportData) => reportData != null
                ? PaginationControls(
                    totalPages: reportData.totalPages,
                    currentPage: reportData.page,
                    onPageSelected: (page) {
                      ref
                          .read(reportPageViewModelProvider.notifier)
                          .updateReportFilters(page: page);
                    },
                  )
                : const SizedBox.shrink(),
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _ReportCheckList extends ConsumerWidget {
  const _ReportCheckList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final warningThreads = ref.watch(paginatedAdminWarningThreadsProvider);

    return warningThreads.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => const Text("Error"),
      data: (data) => data == null || data.items.isEmpty
          ? const SizedBox.shrink()
          : Column(
              spacing: AppDimens.md,
              children: data.items.map((thread) {
                return buildReportCheckListItem(
                  profileUrl: thread.recipientAvatarUrl ?? "",
                  name: thread.recipientName,
                  onPressed: () {
                    context.go(
                      '${RouteNames.adminMessages}/warning-threads/${thread.threadId}',
                      extra: {
                        'recipientName': thread.recipientName,
                        'recipientProfileURL': thread.recipientAvatarUrl ?? '',
                        'isClosed': thread.isClosed,
                      },
                    );
                  },
                );
              }).toList(),
            ),
    );
  }
}

Widget buildReportCheckListItem({
  required String profileUrl,
  required String name,
  required VoidCallback onPressed,
}) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      border: Border.all(color: AppColors.primary),
      borderRadius: BorderRadius.circular(10),
      color: AppColors.primaryLight,
    ),
    child: Row(
      children: [
        ProfilePic(
          imageUrl: profileUrl,
          placeholder: name,
          width: 48,
          height: 48,
          imageCircular: true,
        ),
        const SizedBox(width: AppDimens.md),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
            const Text("Replied on warning"),
          ],
        ),
        const Spacer(),
        PrimaryButton(
          label: "Check",
          onPressed: onPressed,
          width: 120,
          height: 40,
        ),
      ],
    ),
  );
}

class _ReportFilterBox extends ConsumerWidget {
  final ValueChanged<int> onTabChanged;

  const _ReportFilterBox({required this.onTabChanged});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F2F8),
                    borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                  ),
                  padding: const EdgeInsets.all(4),
                  child: TabBar(
                    onTap: (index) {
                      onTabChanged(index); // Notify parent layout
                      final status = index == 0 ? 'pending' : 'processed';
                      ref
                          .read(reportPageViewModelProvider.notifier)
                          .updateReportFilters(status: status, page: 1);
                    },
                    dividerColor: Colors.transparent,
                    indicator: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                    ),
                    indicatorSize: TabBarIndicatorSize.tab,
                    labelColor: Colors.white,
                    unselectedLabelColor: AppColors.textPrimary,
                    labelStyle: const TextStyle(
                      fontSize: AppDimens.fontMd,
                      fontWeight: FontWeight.w600,
                    ),
                    unselectedLabelStyle: const TextStyle(
                      fontSize: AppDimens.fontMd,
                      fontWeight: FontWeight.w500,
                    ),
                    tabs: const [
                      Tab(text: "Pending"),
                      Tab(text: "Processed"),
                    ],
                  ),
                ),
              ),
              Spacer(),
              SizedBox(
                width: 200,
                height: 45,
                child: CustomComboBox(
                  hintText: "Month",
                  selectedIndex: -1,
                  items: const [
                    DropdownMenuItem(value: "1", child: Text("January")),
                    DropdownMenuItem(value: "2", child: Text("February")),
                    DropdownMenuItem(value: "3", child: Text("March")),
                    DropdownMenuItem(value: "4", child: Text("April")),
                    DropdownMenuItem(value: "5", child: Text("May")),
                    DropdownMenuItem(value: "6", child: Text("June")),
                    DropdownMenuItem(value: "7", child: Text("July")),
                    DropdownMenuItem(value: "8", child: Text("August")),
                    DropdownMenuItem(value: "9", child: Text("September")),
                    DropdownMenuItem(value: "10", child: Text("October")),
                    DropdownMenuItem(value: "11", child: Text("November")),
                    DropdownMenuItem(value: "12", child: Text("December")),
                  ],
                  onChanged: (index) {
                    ref
                        .read(reportPageViewModelProvider.notifier)
                        .updateReportFilters(month: index + 1);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.md),
        ],
      ),
    );
  }
}

class _ReportTable extends ConsumerWidget {
  final String currentTab;
  const _ReportTable({required this.currentTab});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportsAsyncValue = ref.watch(reportPageViewModelProvider);

    return reportsAsyncValue.when(
      data: (reportData) {
        if (reportData == null || reportData.items.isEmpty) {
          return const Expanded(
            child: Center(child: Text('No reports found.')),
          );
        }
        return Expanded(
          child: AppDataTable(
            columns: [
              DataColumn(label: Text('ID')),
              DataColumn(label: Text('Reporter')),
              DataColumn(label: Text('Reported User')),
              DataColumn(label: Text('Reason')),
              DataColumn(label: Text('Date')),
              DataColumn(label: Text('Status')),
              DataColumn(label: Text('View')),
              if (currentTab == "processed")
                DataColumn(label: Text('Chat History')),
            ],
            rows: reportData.items.map((report) {
              return DataRow(
                cells: [
                  DataCell(Text(report.reportRef)),
                  DataCell(
                    Text(
                      "${report.reporter.firstName} ${report.reporter.lastName}",
                    ),
                  ),
                  DataCell(
                    Text(
                      "${report.subjectUser.firstName} ${report.subjectUser.lastName}",
                    ),
                  ),
                  DataCell(Text(report.reportKind)),
                  DataCell(
                    Text(report.createdAt.split('T')[0]),
                  ), // Display date only
                  DataCell(buildStatus(report.status)),
                  DataCell(
                    InkWell(
                      onTap: () => showAdminReportDetailDialog(
                        context,
                        reportID: report.id,
                      ),
                      child: const ReusableSvgImage(
                        assetPath: "assets/icons/view_icon.svg",
                      ),
                    ),
                  ),
                  if (currentTab == 'processed')
                    DataCell(
                      (report.warningThreadId != null)
                          ? InkWell(
                              onTap: () async {
                                try {
                                  final repo = ref.read(
                                    reportRepositoryProvider,
                                  );
                                  Uint8List? fileBytes;
                                  String fileName = '';
                                  fileBytes = await repo
                                      .exportWarningThreadMessages(
                                        GetWtMessageExportRequestModel(
                                          id: report.warningThreadId ?? "",
                                        ),
                                      );
                                  fileName =
                                      'warning_thread_${report.warningThreadId}.pdf';

                                  if (fileBytes != null &&
                                      fileBytes.isNotEmpty) {
                                    // Trigger download for web
                                    final blob = html.Blob([
                                      fileBytes,
                                    ], 'application/pdf');
                                    final url =
                                        html.Url.createObjectUrlFromBlob(blob);
                                    final anchor = html.AnchorElement(href: url)
                                      ..setAttribute("download", fileName)
                                      ..click();
                                    html.Url.revokeObjectUrl(url);
                                  } else {
                                    debugPrint('No file content to download.');
                                  }
                                } on DioException catch (e) {
                                  String message =
                                      e.response?.data['message'] ??
                                      "Something went wrong";
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(message),
                                      backgroundColor: Colors.redAccent,
                                    ),
                                  );
                                } catch (e) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(e.toString()),
                                      backgroundColor: Colors.redAccent,
                                    ),
                                  );
                                }
                              },
                              child: Text(
                                'Download',
                                style: TextStyle(
                                  color: Theme.of(context).primaryColor,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            )
                          : SizedBox(),
                    ),
                ],
              );
            }).toList(),
          ),
        );
      },
      loading: () =>
          const Expanded(child: Center(child: CircularProgressIndicator())),
      error: (error, stack) =>
          Expanded(child: Center(child: Text('Error loading reports: $error'))),
    );
  }
}
