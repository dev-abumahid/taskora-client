import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/extensions/time_parsing.dart';
import 'package:service_marketplace_au_frontend/features/admin/verify/models/verification_submission.dart';
import 'package:service_marketplace_au_frontend/features/admin/verify/viewmodel/verification_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/page_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/reusable_svg_image.dart';

class AdminVerificationPage extends ConsumerStatefulWidget {
  const AdminVerificationPage({super.key});

  @override
  ConsumerState<AdminVerificationPage> createState() =>
      _AdminVerificationPageState();
}

class _AdminVerificationPageState extends ConsumerState<AdminVerificationPage> {
  String _selectedTab = 'pending';
  int? _selectedMonth; // 1-12

  final List<String> _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.microtask(() {
        ref.invalidate(verificationListViewModelProvider);
      });
      final notifier = ref.read(verificationListViewModelProvider.notifier);
      setState(() {
        _selectedTab = notifier.statusFilter ?? 'pending';
        _selectedMonth = notifier.monthFilter;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(verificationListViewModelProvider);

    return Padding(
      padding: const EdgeInsets.all(AppDimens.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PageBar(title: "Verification"),
          const SizedBox(height: AppDimens.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [_buildTabs(), _buildDateFilter()],
          ),
          const SizedBox(height: AppDimens.lg),
          Expanded(
            child: state.when(
              data: (submissions) {
                if (submissions.isEmpty) {
                  return const Center(child: Text("No verifications found"));
                }
                return ListView.separated(
                  itemCount: submissions.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: AppDimens.md),
                  itemBuilder: (context, index) {
                    final submission = submissions[index];
                    return _buildVerificationItem(submission);
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text("Error: $err")),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildTabItem('pending', 'Pending'),
          _buildTabItem('approved', 'Approved'),
          _buildTabItem('rejected', 'Rejected'),
        ],
      ),
    );
  }

  Widget _buildTabItem(String value, String label) {
    final isSelected = _selectedTab == value;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedTab = value);
        ref
            .read(verificationListViewModelProvider.notifier)
            .updateFilter(status: value);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimens.xl,
          vertical: AppDimens.sm,
        ),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(AppDimens.radiusSm),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? Colors.black : Colors.grey,
          ),
        ),
      ),
    );
  }

  Widget _buildDateFilter() {
    return PopupMenuButton<int>(
      initialValue: _selectedMonth ?? -1,
      onSelected: (int value) {
        setState(() {
          _selectedMonth = value == -1 ? null : value;
        });
        // Pass value or -1 to clear it
        ref
            .read(verificationListViewModelProvider.notifier)
            .updateFilter(month: value);
      },
      itemBuilder: (context) {
        return [
          const PopupMenuItem<int>(value: -1, child: Text("All Months")),
          ...List.generate(12, (index) {
            return PopupMenuItem<int>(
              value: index + 1,
              child: Text(_months[index]),
            );
          }),
        ];
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimens.md,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: AppColors.cardBorder),
          borderRadius: BorderRadius.circular(AppDimens.radiusSm),
        ),
        child: Row(
          children: [
            Text(
              _selectedMonth == null
                  ? "All Months"
                  : _months[_selectedMonth! - 1],
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.keyboard_arrow_down, color: Colors.grey, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildVerificationItem(VerificationSubmissionListItem submission) {
    // Generate initials from name
    final name = submission.name ?? 'Unknown';
    String initials = '';
    final nameParts = name.split(' ');
    if (nameParts.isNotEmpty) {
      initials += nameParts[0][0].toUpperCase();
      if (nameParts.length > 1) {
        initials += nameParts[1][0].toUpperCase();
      }
    }

    final categoryText = submission.categories.isNotEmpty
        ? submission.categories.first
        : null;
    final dateText =
        (submission.submissionDate != null &&
            submission.submissionDate!.isNotEmpty)
        ? 'Submitted on ${submission.submissionDate!.split('T')[0]}'
        : null;

    final subtitle = [categoryText, dateText].whereType<String>().join(' · ');

    return InkWell(
      onTap: () {
        context.push('/admin/verify/verification/${submission.id}');
      },
      child: Container(
        padding: const EdgeInsets.all(AppDimens.lg),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: Colors.grey[200],
              child: Text(
                initials,
                style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: AppDimens.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(4),
              ),
              child: const ReusableSvgImage(
                assetPath: "assets/icons/view_icon.svg",
              ),
            ),
            const SizedBox(width: AppDimens.md),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: _getStatusColor(_selectedTab).withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _getStatusColor(_selectedTab)),
              ),
              child: Text(
                _selectedTab == 'pending'
                    ? 'Pending'
                    : (_selectedTab == 'approved' ? 'Approved' : 'Rejected'),
                style: TextStyle(
                  color: _getStatusColor(_selectedTab),
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'approved':
        return Colors.blue; // The mockup shows blue outlines for approved
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
