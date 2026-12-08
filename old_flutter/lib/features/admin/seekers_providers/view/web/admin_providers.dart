import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/functions.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/view/web/dialog/admin_providers_detail.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/view/web/dialog/user_status_dialog.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/view/web/widget/app_data_table.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/view/web/widget/pagination_controller_widget.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/status_widget.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/viewmodel/providers_list_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_combo_box.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/page_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/reusable_svg_image.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/searchbar.dart';

class AdminProvidersPage extends ConsumerWidget {
  const AdminProvidersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final providersState = ref.watch(providersListViewModelProvider);

    return Padding(
      padding: const EdgeInsets.all(AppDimens.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PageBar(title: "Providers"),
          const SizedBox(height: AppDimens.lg),
          const ProvidersFilterHeader(),
          const SizedBox(height: AppDimens.lg),
          Expanded(
            child: providersState.when(
              data: (data) => Column(
                children: [
                  Expanded(
                    child: AppDataTable(
                      columns: const [
                        DataColumn(label: Text('Name')),
                        DataColumn(label: Text('Category')),
                        DataColumn(label: Text('Rating')),
                        DataColumn(label: Text('Status')),
                        DataColumn(label: Text('Joined')),
                        DataColumn(label: Text('Earnings')),
                        DataColumn(label: Text('Verification')),
                        DataColumn(
                          label: Text('Action'),
                          columnWidth: FixedColumnWidth(150),
                        ),
                      ],
                      rows: (data?.items ?? []).map((provider) {
                        return DataRow(
                          cells: [
                            DataCell(Text(provider.name ?? '-')),
                            DataCell(Text(provider.category ?? '-')),
                            DataCell(
                              Row(
                                children: [
                                  const Icon(
                                    Icons.star,
                                    color: Color(0xFFFFB400),
                                    size: 16,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(provider.rating?.toString() ?? '0.0'),
                                ],
                              ),
                            ),
                            DataCell(buildStatus(provider.status)),
                            DataCell(
                              Text(
                                DateFormat('MMM dd, yyyy').format(
                                  DateTime.parse(provider.joinedAt).toLocal(),
                                ),
                              ),
                            ),
                            DataCell(
                              Text(
                                currencyFormat(
                                  provider.currency,
                                  provider.totalEarnings,
                                ),
                              ),
                            ),
                            DataCell(buildStatus(provider.verificationStatus)),
                            DataCell(
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                spacing: AppDimens.md,
                                children: [
                                  InkWell(
                                    onTap: () => showAdminProvidersDetailDialog(
                                      context,
                                      providerID: provider.id,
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
                                                provider.status == "active",
                                            userName: provider.name ?? "User",
                                          );

                                      if (confirmed != true) return;

                                      final notifier = ref.read(
                                        providersListViewModelProvider.notifier,
                                      );

                                      provider.status == "active"
                                          ? await notifier.deactivateUser(
                                              provider.id,
                                            )
                                          : await notifier.reactivateUser(
                                              provider.id,
                                            );
                                    },
                                    child:
                                        (provider.status == "active" ||
                                            provider.status == "inactive")
                                        ? ReusableSvgImage(
                                            assetPath:
                                                (provider.status == "active")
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
                      noDataMessage: "No providers found",
                    ),
                  ),
                  if (data != null) ...[
                    const SizedBox(height: AppDimens.lg),
                    PaginationControls(
                      currentPage: data.page,
                      totalPages: data.totalPages,
                      onPageSelected: (page) => ref
                          .read(providersListViewModelProvider.notifier)
                          .updateProviderFilters(page: page),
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

class ProvidersFilterHeader extends ConsumerStatefulWidget {
  const ProvidersFilterHeader({super.key});

  @override
  ConsumerState<ProvidersFilterHeader> createState() =>
      _ProvidersFilterHeaderState();
}

class _ProvidersFilterHeaderState extends ConsumerState<ProvidersFilterHeader> {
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
          .read(providersListViewModelProvider.notifier)
          .updateProviderFilters(search: query, page: 1);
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
                  .read(providersListViewModelProvider.notifier)
                  .updateProviderFilters(isActive: isActive, page: 1);
            },
          ),
        ),
      ],
    );
  }
}
