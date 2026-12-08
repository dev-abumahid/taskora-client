import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/admin/verify/models/certification_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/verify/view/web/dialogs/verify_certification_dialog.dart';
import 'package:service_marketplace_au_frontend/features/admin/verify/viewmodel/certification_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/page_bar.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';

class AdminCertificationPage extends ConsumerStatefulWidget {
  const AdminCertificationPage({super.key});

  @override
  ConsumerState<AdminCertificationPage> createState() =>
      _AdminCertificationPageState();
}

class _AdminCertificationPageState
    extends ConsumerState<AdminCertificationPage> {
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
        ref.invalidate(certificationListViewModelProvider);
      });
      final notifier = ref.read(certificationListViewModelProvider.notifier);
      setState(() {
        _selectedTab = notifier.statusFilter;
        _selectedMonth = notifier.monthFilter;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(certificationListViewModelProvider);

    return Padding(
      padding: const EdgeInsets.all(AppDimens.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PageBar(title: "Certification"),
          const SizedBox(height: AppDimens.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [_buildTabs(), _buildDateFilter()],
          ),
          const SizedBox(height: AppDimens.lg),
          Expanded(
            child: state.when(
              data: (certifications) {
                if (certifications.isEmpty) {
                  return const Center(child: Text("No certifications found"));
                }
                return ListView.separated(
                  itemCount: certifications.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: AppDimens.md),
                  itemBuilder: (context, index) {
                    final cert = certifications[index];
                    return _buildCertificationItem(cert);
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
          _buildTabItem('accepted', 'Accepted'),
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
            .read(certificationListViewModelProvider.notifier)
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

  Widget _buildCertificationItem(CertificationListItem cert) {
    return InkWell(
      onTap: () {
        final route = RouteNames.adminVerifyCertificationDetails.replaceAll(
          ':id',
          cert.providerId,
        );
        context
            .push(route, extra: cert.providerName ?? 'Unknown Provider')
            .then((_) {
              // Refresh list when coming back, in case status changed
              ref
                  .read(certificationListViewModelProvider.notifier)
                  .updateFilter(status: _selectedTab);
            });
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
              backgroundImage: cert.providerAvatarUrl != null
                  ? NetworkImage(cert.providerAvatarUrl!)
                  : null,
              child: cert.providerAvatarUrl == null
                  ? const Icon(Icons.person, color: Colors.grey)
                  : null,
            ),
            const SizedBox(width: AppDimens.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    cert.providerName ?? 'Unknown Provider',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (cert.submittedOn != null)
                    Text(
                      "Submitted ${DateFormat('yyyy-MM-dd').format(cert.submittedOn!)}",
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
              child: const Icon(
                Icons.remove_red_eye_outlined,
                size: 20,
                color: Colors.grey,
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
                _selectedTab.toUpperCase(),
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
      case 'accepted':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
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
            .read(certificationListViewModelProvider.notifier)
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
}
