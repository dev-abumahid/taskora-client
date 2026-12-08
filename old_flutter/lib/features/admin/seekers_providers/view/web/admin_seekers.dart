import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/view/web/dialog/admin_seeker_detail.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/view/web/dialog/user_status_dialog.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/view/web/widget/app_data_table.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/view/web/widget/pagination_controller_widget.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/status_widget.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/viewmodel/seekers_list_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_combo_box.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/page_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/reusable_svg_image.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/searchbar.dart';

class AdminSeekersPage extends ConsumerWidget {
  const AdminSeekersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seekersState = ref.watch(seekersListViewModelProvider);

    return Padding(
      padding: const EdgeInsets.all(AppDimens.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PageBar(title: "Seekers"),
          const SizedBox(height: AppDimens.lg),
          const SeekersFilterHeader(),
          const SizedBox(height: AppDimens.lg),
          Expanded(
            child: seekersState.when(
              data: (data) => Column(
                children: [
                  Expanded(
                    child: AppDataTable(
                      columns: const [
                        DataColumn(label: Text('Name')),
                        DataColumn(label: Text('Email')),
                        DataColumn(label: Text('Status')),
                        DataColumn(label: Text('Total Jobs')),
                        DataColumn(label: Text('Joined')),
                        DataColumn(
                          label: Text('Action'),
                          columnWidth: FixedColumnWidth(150),
                        ),
                      ],
                      rows: (data?.items ?? []).map((seeker) {
                        return DataRow(
                          cells: [
                            DataCell(Text(seeker.name ?? '-')),
                            DataCell(Text(seeker.email ?? '-')),
                            DataCell(buildStatus(seeker.status)),
                            DataCell(Text(seeker.totalJobs.toString())),
                            DataCell(
                              Text(
                                DateFormat('MMM dd, yyyy').format(
                                  DateTime.parse(seeker.joinedAt).toLocal(),
                                ),
                              ),
                            ),
                            DataCell(
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                spacing: AppDimens.md,
                                children: [
                                  InkWell(
                                    onTap: () => showAdminSeekerDetailsDialog(
                                      context,
                                      seekerID: seeker.id,
                                    ),
                                    child: const ReusableSvgImage(
                                      assetPath: "assets/icons/view_icon.svg",
                                    ),
                                  ),
                                  InkWell(
                                    onTap: () async {
                                      final confirmed =
                                          await showUserStatusDialog(
                                            context,
                                            currentlyActive:
                                                seeker.status == "active",
                                            userName: seeker.name ?? "N/A",
                                          );

                                      if (!context.mounted) return;

                                      if (confirmed != true) return;

                                      final notifier = ref.read(
                                        seekersListViewModelProvider.notifier,
                                      );

                                      seeker.status == "active"
                                          ? await notifier.deactivateUser(
                                              seeker.id,
                                            )
                                          : await notifier.reactivateUser(
                                              seeker.id,
                                            );
                                    },
                                    child:
                                        (seeker.status == "active" ||
                                            seeker.status == "inactive")
                                        ? ReusableSvgImage(
                                            assetPath:
                                                (seeker.status == "active")
                                                ? "assets/icons/reject_icon.svg"
                                                : "assets/icons/accept_icon.svg",
                                          )
                                        : SizedBox.shrink(),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                      noDataMessage: "No seekers found",
                    ),
                  ),
                  if (data != null) ...[
                    const SizedBox(height: AppDimens.lg),
                    PaginationControls(
                      currentPage: data.page,
                      totalPages: data.totalPages,
                      onPageSelected: (page) => ref
                          .read(seekersListViewModelProvider.notifier)
                          .updateFilters(page: page),
                    ),
                  ],
                ],
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text("Error: $err")),
            ),
          ),
        ],
      ),
    );
  }
}

class SeekersFilterHeader extends ConsumerStatefulWidget {
  const SeekersFilterHeader({super.key});

  @override
  ConsumerState<SeekersFilterHeader> createState() =>
      _SeekersFilterHeaderState();
}

class _SeekersFilterHeaderState extends ConsumerState<SeekersFilterHeader> {
  late final TextEditingController _searchController;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      ref
          .read(seekersListViewModelProvider.notifier)
          .updateFilters(search: query, page: 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 500,
          height: 40,
          child: CustomSearchBar(
            controller: _searchController,
            onDone: _onSearchChanged,
            borderRadius: BorderRadius.circular(AppDimens.radiusSm),
            hintColor: const Color(0xFF717272),
            backgroundColor: Colors.white,
            border: Border.all(color: AppColors.cardBorder, width: 1),
          ),
        ),
        const Spacer(),
        SizedBox(
          width: 150,
          height: 40,
          child: CustomComboBox(
            hintText: "Status",
            items: const [
              DropdownMenuItem(value: "all", child: Text("All")),
              DropdownMenuItem(value: "active", child: Text("Active")),
              DropdownMenuItem(value: "inactive", child: Text("Inactive")),
            ],
            border: const BorderSide(color: AppColors.cardBorder, width: 1),
            onChanged: (index) {
              bool? isActive;
              if (index == 0) isActive = null;
              if (index == 1) isActive = true;
              if (index == 2) isActive = false;
              ref
                  .read(seekersListViewModelProvider.notifier)
                  .updateFilters(isActive: isActive, page: 1);
            },
          ),
        ),
      ],
    );
  }
}
