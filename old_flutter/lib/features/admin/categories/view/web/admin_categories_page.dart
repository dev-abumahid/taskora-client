import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/admin/categories/model/admin_category_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/categories/view/web/dialog/category_detail_dialog.dart';
import 'package:service_marketplace_au_frontend/features/admin/categories/view/web/dialog/category_form_dialog.dart';
import 'package:service_marketplace_au_frontend/features/admin/categories/view/web/widget/category_blob_image.dart';
import 'package:service_marketplace_au_frontend/features/admin/categories/viewmodel/admin_categories_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/page_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

class AdminCategoriesPage extends ConsumerStatefulWidget {
  const AdminCategoriesPage({super.key});

  @override
  ConsumerState<AdminCategoriesPage> createState() =>
      _AdminCategoriesPageState();
}

class _AdminCategoriesPageState extends ConsumerState<AdminCategoriesPage> {
  final TextEditingController _searchCtrl = TextEditingController();
  Timer? _debounceTimer;

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearchChanged(String val) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 400), () {
      ref.read(adminCategoriesViewModelProvider.notifier).setSearch(val.trim());
    });
  }

  Future<void> _deleteCategory(AdminCategoryItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 28,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Header with Warning Icon, Title, and Close Button
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 16, 14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF2F2),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFFECACA)),
                        ),
                        child: const Icon(
                          Icons.delete_outline_rounded,
                          color: Color(0xFFDC2626),
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Delete Category',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF111827),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'This action cannot be undone.',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close,
                            size: 20, color: Color(0xFF6B7280)),
                        onPressed: () => Navigator.of(ctx).pop(false),
                        splashRadius: 18,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: Color(0xFFE5E7EB)),

                // Body Message
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RichText(
                        text: TextSpan(
                          style: const TextStyle(
                            fontSize: 13.5,
                            color: Color(0xFF374151),
                            height: 1.5,
                          ),
                          children: [
                            const TextSpan(
                                text: 'Are you sure you want to delete '),
                            TextSpan(
                              text: '"${item.name}"',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF111827),
                              ),
                            ),
                            const TextSpan(
                              text:
                                  '? It will be permanently removed from the system.',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: Color(0xFFE5E7EB)),

                // Footer Buttons (Both same size: height 38, border radius 8)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      SizedBox(
                        height: 38,
                        width: 100,
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(ctx).pop(false),
                          style: OutlinedButton.styleFrom(
                            minimumSize: Size.zero,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            side: const BorderSide(color: Color(0xFFD1D5DB)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            foregroundColor: const Color(0xFF374151),
                          ),
                          child: const Text(
                            'Cancel',
                            style: TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        height: 38,
                        width: 155,
                        child: ElevatedButton.icon(
                          onPressed: () => Navigator.of(ctx).pop(true),
                          icon: const Icon(Icons.delete_outline_rounded, size: 16),
                          label: const Text(
                            'Delete Category',
                            style: TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFDC2626),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            minimumSize: Size.zero,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (confirmed == true && mounted) {
      try {
        await ref
            .read(adminCategoriesViewModelProvider.notifier)
            .deleteCategory(item.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Category "${item.name}" deleted successfully.'),
              backgroundColor: const Color(0xFF059669),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to delete category: $e'),
              backgroundColor: const Color(0xFFDC2626),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(adminCategoriesViewModelProvider);
    final isMobile = LayoutUtils.isMobile(context);
    final isMobileOrTablet = LayoutUtils.isMobileOrTablet(context);

    final horizontalPadding = isMobile
        ? AppDimens.md
        : (isMobileOrTablet ? AppDimens.lg : AppDimens.pageHPadding);
    final verticalPadding = isMobile ? AppDimens.md : AppDimens.xl;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          horizontalPadding,
          verticalPadding,
          horizontalPadding,
          verticalPadding * 1.5,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Page Header Row
            _buildPageHeader(context, state),
            const SizedBox(height: AppDimens.lg),

            // Table Card
            _buildTableCard(context, state),
          ],
        ),
      ),
    );
  }

  Widget _buildPageHeader(BuildContext context, AdminCategoriesState state) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 650;

        final searchField = SizedBox(
          width: isNarrow ? double.infinity : 240,
          height: 38,
          child: TextField(
            controller: _searchCtrl,
            onChanged: _onSearchChanged,
            decoration: InputDecoration(
              hintText: 'Search categories...',
              hintStyle:
                  const TextStyle(fontSize: 12.5, color: Color(0xFF9CA3AF)),
              prefixIcon:
                  const Icon(Icons.search, size: 18, color: Color(0xFF9CA3AF)),
              suffixIcon: _searchCtrl.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 15),
                      onPressed: () {
                        _searchCtrl.clear();
                        ref
                            .read(adminCategoriesViewModelProvider.notifier)
                            .setSearch('');
                      },
                    )
                  : null,
              contentPadding: const EdgeInsets.symmetric(horizontal: 10),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.primaryNew),
              ),
            ),
            style: const TextStyle(fontSize: 13),
          ),
        );

        final refreshBtn = InkWell(
          onTap: state.isLoading
              ? null
              : () =>
                  ref.read(adminCategoriesViewModelProvider.notifier).refresh(),
          borderRadius: BorderRadius.circular(8),
          child: Container(
            height: 38,
            width: 38,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: state.isLoading
                ? const Center(
                    child: SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.primaryNew,
                      ),
                    ),
                  )
                : const Icon(
                    Icons.refresh_rounded,
                    size: 20,
                    color: Color(0xFF4B5563),
                  ),
          ),
        );

        final addBtn = PrimaryButton(
          label: '+ Add Category',
          onPressed: () => showCategoryFormDialog(context: context),
          height: 38,
          width: isNarrow ? double.infinity : 155,
          fontSize: 12.5,
          color: AppColors.primaryNew,
        );

        if (isNarrow) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PageBar(title: 'Categories'),
              const SizedBox(height: 12),
              searchField,
              const SizedBox(height: 10),
              Row(
                children: [
                  refreshBtn,
                  const SizedBox(width: 8),
                  Expanded(child: addBtn),
                ],
              ),
            ],
          );
        }

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const PageBar(title: 'Categories'),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                searchField,
                const SizedBox(width: 8),
                refreshBtn,
                const SizedBox(width: 8),
                addBtn,
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildTableCard(BuildContext context, AdminCategoriesState state) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Content
          if (state.isLoading && state.categories.isEmpty)
            const Padding(
              padding: EdgeInsets.all(48),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.primaryNew),
              ),
            )
          else if (state.error != null && state.categories.isEmpty)
            Padding(
              padding: const EdgeInsets.all(40),
              child: Center(
                child: Column(
                  children: [
                    const Icon(Icons.error_outline_rounded,
                        size: 36, color: Color(0xFFDC2626)),
                    const SizedBox(height: 10),
                    Text(
                      state.error!,
                      style: const TextStyle(
                          fontSize: 13, color: Color(0xFF991B1B)),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () => ref
                          .read(adminCategoriesViewModelProvider.notifier)
                          .refresh(),
                      child: const Text('Try Again'),
                    ),
                  ],
                ),
              ),
            )
          else if (state.categories.isEmpty)
            Padding(
              padding: const EdgeInsets.all(48),
              child: Center(
                child: Column(
                  children: [
                    const Icon(Icons.category_outlined,
                        size: 38, color: Color(0xFF9CA3AF)),
                    const SizedBox(height: 10),
                    Text(
                      state.searchQuery.isNotEmpty
                          ? 'No categories found matching "${state.searchQuery}"'
                          : 'No categories available yet.',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            _buildDataTable(state.categories),

          const Divider(height: 1, color: Color(0xFFE5E7EB)),

          // Footer Pagination
          _buildPaginationFooter(state),
        ],
      ),
    );
  }

  Widget _buildDataTable(List<AdminCategoryItem> items) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: constraints.maxWidth > 850 ? constraints.maxWidth : 850,
            ),
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(const Color(0xFFF9FAFB)),
              headingTextStyle: const TextStyle(
                color: Color(0xFF4B5563),
                fontWeight: FontWeight.w600,
                fontSize: 12.5,
              ),
              dataRowMinHeight: 60,
              dataRowMaxHeight: 60,
              dataRowColor: WidgetStateProperty.resolveWith<Color?>((states) {
                if (states.contains(WidgetState.hovered)) {
                  return const Color(0xFFF8FAFC);
                }
                return null;
              }),
              horizontalMargin: 20,
              columnSpacing: 24,
              columns: const [
                DataColumn(label: Text('CATEGORY NAME')),
                DataColumn(label: Text('MCC')),
                DataColumn(label: Text('SERVICES')),
                DataColumn(label: Text('SKILLS')),
                DataColumn(label: Text('ID')),
                DataColumn(
                  label: Center(child: Text('ACTION')),
                ),
              ],
              rows: items.map((cat) {
                return DataRow(
                  cells: [
                    // 1. Name with Icon thumbnail
                    DataCell(
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CategoryBlobImage(
                            blobUrl: cat.iconUrl,
                            width: 32,
                            height: 32,
                            borderRadius: BorderRadius.circular(6),
                            placeholder: _defaultThumb(),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            cat.name,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF111827),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // 2. MCC
                    DataCell(
                      Text(
                        cat.mcc != null && cat.mcc!.isNotEmpty ? cat.mcc! : '-',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF4B5563),
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),

                    // 3. Services Count / Preview
                    DataCell(
                      cat.marketingServiceList.isNotEmpty
                          ? Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF3F4F6),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                '${cat.marketingServiceList.length} services',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF374151),
                                ),
                              ),
                            )
                          : const Text(
                              '-',
                              style: TextStyle(color: Color(0xFF9CA3AF)),
                            ),
                    ),

                    // 4. Skills Count / Preview
                    DataCell(
                      cat.skills.isNotEmpty
                          ? Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.primaryNew.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                '${cat.skills.length} skills',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.primaryNew,
                                ),
                              ),
                            )
                          : const Text(
                              '-',
                              style: TextStyle(color: Color(0xFF9CA3AF)),
                            ),
                    ),

                    // 5. Monospace ID with copy
                    DataCell(
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            cat.id.length > 14
                                ? '${cat.id.substring(0, 12)}...'
                                : cat.id,
                            style: const TextStyle(
                              fontSize: 11,
                              fontFamily: 'monospace',
                              color: Color(0xFF6B7280),
                            ),
                          ),
                          const SizedBox(width: 4),
                          InkWell(
                            onTap: () {
                              Clipboard.setData(ClipboardData(text: cat.id));
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Category ID copied'),
                                  duration: Duration(seconds: 1),
                                ),
                              );
                            },
                            child: const Icon(
                              Icons.copy_rounded,
                              size: 13,
                              color: Color(0xFF9CA3AF),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // 6. Action buttons (Eye, Edit, Delete)
                    DataCell(
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Eye Icon (Single GET View)
                          Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(6),
                              hoverColor: AppColors.primaryNew
                                  .withValues(alpha: 0.1),
                              onTap: () => showCategoryDetailDialog(
                                context: context,
                                categoryId: cat.id,
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(5),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryNew
                                      .withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Tooltip(
                                  message: 'View Category Details',
                                  child: Icon(
                                    Icons.visibility_outlined,
                                    size: 16,
                                    color: AppColors.primaryNew,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),

                          // Edit Icon
                          Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(6),
                              hoverColor:
                                  const Color(0xFFF3F4F6),
                              onTap: () => showCategoryFormDialog(
                                context: context,
                                categoryToEdit: cat,
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(5),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF9FAFB),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                      color: const Color(0xFFE5E7EB)),
                                ),
                                child: const Tooltip(
                                  message: 'Edit Category',
                                  child: Icon(
                                    Icons.edit_outlined,
                                    size: 16,
                                    color: Color(0xFF4B5563),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),

                          // Delete Icon
                          Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(6),
                              hoverColor:
                                  const Color(0xFFFEF2F2),
                              onTap: () => _deleteCategory(cat),
                              child: Container(
                                padding: const EdgeInsets.all(5),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEF2F2),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                      color: const Color(0xFFFECACA)),
                                ),
                                child: const Tooltip(
                                  message: 'Delete Category',
                                  child: Icon(
                                    Icons.delete_outline_rounded,
                                    size: 16,
                                    color: Color(0xFFDC2626),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }

  Widget _defaultThumb() {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: AppColors.primaryNew.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: const Icon(
        Icons.category_rounded,
        size: 16,
        color: AppColors.primaryNew,
      ),
    );
  }

  Widget _buildPaginationFooter(AdminCategoriesState state) {
    final count = state.categories.length;
    final start = count == 0 ? 0 : (state.page - 1) * state.limit + 1;
    final end = count == 0 ? 0 : start + count - 1;
    final canGoPrev = !state.isLoading && state.page > 1;
    final canGoNext =
        !state.isLoading && (state.hasMore || state.page < state.totalPages);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 640;

        final statusText = Text(
          count > 0
              ? (state.hasExactTotal
                    ? 'Showing $start to $end of ${state.total} categories'
                    : 'Showing $start to $end categories')
              : 'No categories to display',
          style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
        );

        final perPageDropdown = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Per page: ',
              style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
            ),
            DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                value: state.limit,
                items: const [
                  DropdownMenuItem(value: 10, child: Text('10')),
                  DropdownMenuItem(value: 20, child: Text('20')),
                  DropdownMenuItem(value: 50, child: Text('50')),
                ],
                onChanged: state.isLoading
                    ? null
                    : (val) {
                        if (val != null) {
                          ref
                              .read(adminCategoriesViewModelProvider.notifier)
                              .setLimit(val);
                        }
                      },
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF374151),
                ),
              ),
            ),
          ],
        );

        final paginationButtons = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Previous Button (Exact same size: 80x32)
            SizedBox(
              height: 32,
              width: 80,
              child: OutlinedButton(
                onPressed: canGoPrev
                    ? () => ref
                        .read(adminCategoriesViewModelProvider.notifier)
                        .setPage(state.page - 1)
                    : null,
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.zero,
                  side: BorderSide(
                    color: canGoPrev
                        ? const Color(0xFFD1D5DB)
                        : const Color(0xFFE5E7EB),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  foregroundColor: canGoPrev
                      ? const Color(0xFF374151)
                      : const Color(0xFF9CA3AF),
                ),
                child: const Text(
                  'Previous',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                ),
              ),
            ),
            const SizedBox(width: 8),

            // Page Indicator (Exact same height: 32)
            Container(
              height: 32,
              constraints: const BoxConstraints(minWidth: 54),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.primaryNew.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: AppColors.primaryNew.withValues(alpha: 0.25),
                ),
              ),
              child: Text(
                state.hasExactTotal
                    ? '${state.page} / ${state.totalPages > 0 ? state.totalPages : 1}'
                    : 'Page ${state.page}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryNew,
                ),
              ),
            ),
            const SizedBox(width: 8),

            // Next Button (Exact same size: 80x32)
            SizedBox(
              height: 32,
              width: 80,
              child: OutlinedButton(
                onPressed: canGoNext
                    ? () => ref
                        .read(adminCategoriesViewModelProvider.notifier)
                        .setPage(state.page + 1)
                    : null,
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.zero,
                  side: BorderSide(
                    color: canGoNext
                        ? const Color(0xFFD1D5DB)
                        : const Color(0xFFE5E7EB),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  foregroundColor: canGoNext
                      ? const Color(0xFF374151)
                      : const Color(0xFF9CA3AF),
                ),
                child: const Text(
                  'Next',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                ),
              ),
            ),
          ],
        );

        if (isNarrow) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                statusText,
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    perPageDropdown,
                    paginationButtons,
                  ],
                ),
              ],
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              statusText,
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  perPageDropdown,
                  const SizedBox(width: 14),
                  paginationButtons,
                ],
              ),
            ],
          ),
        );
      },
    );
  }
  }

