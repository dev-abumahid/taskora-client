import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/extensions.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/chat/viewmodel/chat_repository.dart';
import 'package:service_marketplace_au_frontend/features/seeker/booking/model/seeker_booking_detail.dart';
import 'package:service_marketplace_au_frontend/features/seeker/booking/model/seeker_booking_list_item.dart';
import 'package:service_marketplace_au_frontend/features/seeker/booking/viewmodel/seeker_booking_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_paginated_listview.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/page_bar.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Root page
// ─────────────────────────────────────────────────────────────────────────────
class SeekerBookingsPage extends StatelessWidget {
  const SeekerBookingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(AppDimens.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppDimens.xl,
        children: [
          PageBar(title: "My Bookings"),
          Expanded(child: _BookingsTabbedContent()),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Tab controller + TabBar
// ─────────────────────────────────────────────────────────────────────────────
class _BookingsTabbedContent extends ConsumerWidget {
  const _BookingsTabbedContent();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppDimens.radiusMd),
              border: Border.all(color: const Color(0xFFEBF0FA)),
            ),
            child: TabBar(
              dividerColor: Colors.transparent,
              indicator: BoxDecoration(
                color: const Color(0xFFEBF0FA),
                borderRadius: BorderRadius.circular(AppDimens.radiusMd),
              ),
              indicatorColor: Colors.transparent,
              indicatorSize: TabBarIndicatorSize.tab,
              labelColor: const Color(0xFF0E0E0E),
              unselectedLabelColor: const Color(0xFF0E0E0E),
              labelStyle: const TextStyle(
                fontSize: AppDimens.fontLg,
                fontWeight: FontWeight.w600,
              ),
              unselectedLabelStyle: const TextStyle(
                fontSize: AppDimens.fontLg,
                fontWeight: FontWeight.w500,
              ),
              tabs: const [
                Tab(text: 'All'),
                Tab(text: 'Pending'),
                Tab(text: 'Processed'),
              ],
            ),
          ),
          const SizedBox(height: AppDimens.lg),
          const Expanded(
            child: TabBarView(
              physics: NeverScrollableScrollPhysics(),
              children: [
                _BookingTableView(),
                _BookingTableView(status: 'pending'),
                _BookingTableView(status: 'processed'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Bookings table for a given status filter
// ─────────────────────────────────────────────────────────────────────────────
class _BookingTableView extends ConsumerStatefulWidget {
  final String? status;
  const _BookingTableView({this.status});

  @override
  ConsumerState<_BookingTableView> createState() => _BookingTableViewState();
}

class _BookingTableViewState extends ConsumerState<_BookingTableView>
    with AutomaticKeepAliveClientMixin {
  List<SeekerBookingListItem> _items = [];
  bool _loading = true;
  bool _isLoadingMore = false;
  int _currentPage = 1;
  int _totalItems = 0;
  String? _error;

  late final ScrollController _horizontalScrollController;

  bool get _hasMore => _items.length < _totalItems;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _horizontalScrollController = ScrollController();
    _loadInitial();
  }

  Future<void> _loadInitial() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
      _currentPage = 1;
    });

    try {
      final res = await ref
          .read(seekerBookingViewModelProvider.notifier)
          .getBookings(page: 1, status: widget.status);
      if (mounted) {
        setState(() {
          _items = res.items;
          _totalItems = res.total;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loadMore() async {
    if (_isLoadingMore || !_hasMore) return;

    setState(() => _isLoadingMore = true);

    try {
      final nextPage = _currentPage + 1;
      final res = await ref
          .read(seekerBookingViewModelProvider.notifier)
          .getBookings(page: nextPage, status: widget.status);

      if (mounted) {
        setState(() {
          _currentPage = nextPage;
          _items.addAll(res.items);
          _totalItems = res.total;
        });
      }
    } catch (_) {
      // Handle error
    } finally {
      if (mounted) setState(() => _isLoadingMore = false);
    }
  }

  @override
  void dispose() {
    _horizontalScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Failed to load bookings.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppDimens.sm),
            OutlinedButton(onPressed: _loadInitial, child: const Text('Retry')),
          ],
        ),
      );
    }

    if (_items.isEmpty) {
      return const Center(
        child: Text(
          'No bookings found.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      );
    }

    // Set an explicit table width to solve unconstrained horizontal RenderFlex errors
    const tableWidth = 800.0;
    const headerStyle = TextStyle(
      fontWeight: FontWeight.w600,
      fontSize: AppDimens.fontSm,
      color: Color(0xFF374151),
    );
    const cellStyle = TextStyle(fontSize: AppDimens.fontSm);

    Widget headerRow() => Container(
      width: tableWidth,
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.lg,
        vertical: AppDimens.md,
      ),
      color: const Color(0xFFF9FAFB),
      child: const Row(
        children: [
          Expanded(flex: 2, child: Text('Provider', style: headerStyle)),
          Expanded(flex: 2, child: Text('Category', style: headerStyle)),
          Expanded(flex: 2, child: Text('Duration', style: headerStyle)),
          Expanded(flex: 2, child: Text('Status', style: headerStyle)),
          Expanded(flex: 2, child: Text('Details', style: headerStyle)),
        ],
      ),
    );

    Widget dataRow(SeekerBookingListItem item) => SizedBox(
      width: tableWidth,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.lg,
              vertical: AppDimens.md,
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Text(item.providerName ?? 'N/A', style: cellStyle),
                ),
                Expanded(
                  flex: 2,
                  child: Text(item.categoryName ?? 'N/A', style: cellStyle),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    item.durationMonths != null
                        ? '${item.durationMonths} Month'
                        : 'N/A',
                    style: cellStyle,
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: _StatusBadge(status: item.status),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: OutlinedButton(
                      onPressed: () => _openDetail(context, item),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.primary),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimens.md,
                          vertical: AppDimens.xs,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppDimens.radiusMd,
                          ),
                        ),
                      ),
                      child: const Text('View \u203a'),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFEBF0FA)),
        ],
      ),
    );

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFEBF0FA)),
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Calculate max available screen width, but enforce at least 800px
          final double computedWidth = constraints.maxWidth > 800
              ? constraints.maxWidth
              : 800;

          Widget headerRow() => Container(
            width: computedWidth,
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.lg,
              vertical: AppDimens.md,
            ),
            color: const Color(0xFFF9FAFB),
            child: const Row(
              children: [
                Expanded(flex: 2, child: Text('Provider', style: headerStyle)),
                Expanded(flex: 2, child: Text('Category', style: headerStyle)),
                Expanded(flex: 2, child: Text('Duration', style: headerStyle)),
                Expanded(flex: 2, child: Text('Status', style: headerStyle)),
                Expanded(flex: 2, child: Text('Details', style: headerStyle)),
              ],
            ),
          );

          Widget dataRow(SeekerBookingListItem item) => SizedBox(
            width: computedWidth,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimens.lg,
                    vertical: AppDimens.md,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          item.providerName ?? 'N/A',
                          style: cellStyle,
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          item.categoryName ?? 'N/A',
                          style: cellStyle,
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          item.durationMonths != null
                              ? '${item.durationMonths} Month'
                              : 'N/A',
                          style: cellStyle,
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: _StatusBadge(status: item.status),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: OutlinedButton(
                            onPressed: () => _openDetail(context, item),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.primary,
                              side: const BorderSide(color: AppColors.primary),
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppDimens.md,
                                vertical: AppDimens.xs,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppDimens.radiusMd,
                                ),
                              ),
                            ),
                            child: const Text('View \u203a'),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: Color(0xFFEBF0FA)),
              ],
            ),
          );

          return Scrollbar(
            controller: _horizontalScrollController,
            thumbVisibility: true,
            trackVisibility: true,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              controller: _horizontalScrollController,
              child: SizedBox(
                width: computedWidth,
                child: Column(
                  children: [
                    headerRow(),
                    const Divider(height: 1, color: Color(0xFFEBF0FA)),
                    Expanded(
                      child: CustomPaginatedListView<SeekerBookingListItem>(
                        items: _items,
                        hasMore: _hasMore,
                        isLoadingMore: _isLoadingMore,
                        onLoadMore: _loadMore,
                        itemBuilder: (_, item) => dataRow(item),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _openDetail(BuildContext context, SeekerBookingListItem item) {
    showDialog<void>(
      context: context,
      builder: (_) => _BookingDetailDialog(bookingId: item.id),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Status badge pill
// ─────────────────────────────────────────────────────────────────────────────
class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge({required this.status});

  static const _labels = {
    'posted': 'Posted',
    'bidding': 'Bidding',
    'selected': 'Selected',
    'pending': 'Pending',
    'processed': 'Processed',
    'completed': 'Completed',
    'cancelled': 'Cancelled',
    'rejected': 'Rejected',
  };

  static Color _border(String s) {
    switch (s) {
      case 'pending':
      case 'posted':
      case 'bidding':
      case 'selected':
        return const Color(0xFFF59E0B);
      case 'processed':
        return AppColors.primary;
      case 'completed':
        return AppColors.success;
      case 'rejected':
      case 'cancelled':
        return AppColors.error;
      default:
        return AppColors.textSecondary;
    }
  }

  static Color _text(String s) => _border(s);

  static Color _bg(String s) {
    switch (s) {
      case 'pending':
      case 'posted':
      case 'bidding':
      case 'selected':
        return const Color(0xFFFFFBEB);
      case 'in_progress':
        return AppColors.primaryLight;
      case 'completed':
        return const Color(0xFFECFDF5);
      case 'rejected':
      case 'cancelled':
        return const Color(0xFFFEF2F2);
      default:
        return AppColors.divider;
    }
  }

  @override
  Widget build(BuildContext context) {
    final label = _labels[status] ?? status.replaceAll('_', ' ').toUpperCase();
    final border = _border(status);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.sm,
        vertical: AppDimens.xs,
      ),
      decoration: BoxDecoration(
        color: _bg(status),
        border: Border.all(color: border),
        borderRadius: BorderRadius.circular(AppDimens.smMd),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: _text(status),
          fontSize: AppDimens.fontSm,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Detail dialog
// ─────────────────────────────────────────────────────────────────────────────
class _BookingDetailDialog extends ConsumerStatefulWidget {
  final String bookingId;

  const _BookingDetailDialog({required this.bookingId});

  @override
  ConsumerState<_BookingDetailDialog> createState() =>
      _BookingDetailDialogState();
}

class _BookingDetailDialogState extends ConsumerState<_BookingDetailDialog> {
  SeekerBookingDetail? _detail;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final detail = await ref
          .read(seekerBookingViewModelProvider.notifier)
          .getBookingDetail(widget.bookingId);
      if (mounted) setState(() => _detail = detail);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620, maxHeight: 680),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimens.lg,
                AppDimens.lg,
                AppDimens.sm,
                AppDimens.md,
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Booked Service Details',
                      style: TextStyle(
                        fontSize: AppDimens.fontXl2,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                    color: AppColors.error,
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.divider),
            // Body
            Flexible(
              child: _loading
                  ? const Center(
                      heightFactor: 4,
                      child: CircularProgressIndicator(),
                    )
                  : _error != null
                  ? Center(
                      heightFactor: 4,
                      child: Text(
                        'Could not load booking details.',
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(AppDimens.lg),
                      child: _DetailBody(detail: _detail!),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Detail body content
// ─────────────────────────────────────────────────────────────────────────────
class _DetailBody extends ConsumerWidget {
  final SeekerBookingDetail detail;
  const _DetailBody({required this.detail});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppDimens.md,
      children: [
        if (detail.description != null && detail.description!.isNotEmpty)
          const Text(
            'Description',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: AppDimens.fontMd,
              color: AppColors.textPrimary,
            ),
          ),
        if (detail.description != null && detail.description!.isNotEmpty)
          Text(
            detail.description!,
            style: const TextStyle(
              fontSize: AppDimens.fontMd,
              color: AppColors.textSecondary,
            ),
          ),

        const SizedBox(height: AppDimens.sm),
        // Meta info rows
        _InfoRow(label: 'Category', value: detail.categoryName ?? 'N/A'),
        _InfoRow(
          label: 'Duration',
          value: '',
          trailing: Row(
            spacing: AppDimens.sm,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                detail.durationMonths != null
                    ? '${detail.durationMonths} Month'
                    : 'N/A',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: AppDimens.fontMd,
                  color: AppColors.textPrimary,
                ),
              ),
              if (detail.durationFrom != null || detail.durationDays != null)
                Text(
                  [
                    if (detail.durationFrom != null)
                      'From ${detail.durationFrom}',
                    if (detail.durationDays != null) detail.durationDays,
                  ].join(' - '),
                  style: const TextStyle(
                    fontSize: AppDimens.fontSm,
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
        ),
        if (detail.locationText != null)
          _InfoRow(label: 'Location', value: detail.locationText!),

        // Photos
        if (detail.photoUrls.isNotEmpty) ...[
          const Divider(color: AppColors.divider),
          const Text(
            'Photos',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: AppDimens.fontMd,
              color: AppColors.textPrimary,
            ),
          ),
          Wrap(
            spacing: AppDimens.sm,
            runSpacing: AppDimens.sm,
            children: detail.photoUrls
                .map(
                  (url) => ClipRRect(
                    borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                    child: Image.network(
                      url,
                      width: 140,
                      height: 100,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 140,
                        height: 100,
                        color: AppColors.divider,
                        child: const Icon(
                          Icons.broken_image_outlined,
                          color: AppColors.textHint,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],

        // Provider Info and Message Button at the bottom
        if (detail.providerName != null && detail.providerName!.isNotEmpty) ...[
          const SizedBox(height: AppDimens.lg),
          (() {
            final isCompact = LayoutUtils.isMobileOrTablet(context);

            // Core provider avatar + text info block
            final providerInfoBlock = Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundImage: detail.providerAvatarUrl != null
                      ? NetworkImage(detail.providerAvatarUrl!)
                      : null,
                  child: detail.providerAvatarUrl == null
                      ? const Icon(Icons.person)
                      : null,
                ),
                const SizedBox(width: AppDimens.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        detail.providerName!,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: AppDimens.fontMd,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (detail.categoryName != null)
                        Text(
                          detail.categoryName!,
                          style: const TextStyle(
                            fontSize: AppDimens.fontSm,
                            color: AppColors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            );

            // Chat navigation CTA button
            Widget? messageButton;
            messageButton = FilledButton.icon(
              onPressed: () async {
                String? conversationId = detail.conversationId;

                if (conversationId == null || conversationId.isEmpty) {
                  final providerId = detail.providerid;
                  if (providerId == null || providerId.isEmpty) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Cannot start chat: Provider ID or Conversation ID is missing.',
                          ),
                        ),
                      );
                    }
                    return;
                  }

                  try {
                    final repo = ref.read(conversationRepositoryProvider);
                    final response = await repo.createConversation(
                      recipientId: providerId,
                      body: "Hi, I have a message regarding my booking.",
                    );
                    conversationId = response.id;
                    if (context.mounted) {
                      Navigator.of(context).pop();
                      context.go(
                        RouteNames.chatRoom.replaceFirst(
                          ':roomId',
                          conversationId,
                        ),
                      );
                    }
                  } on DioException catch (e) {
                    if (!context.mounted) return;
                    String message =
                        e.response?.data?['message'] ?? "Something went wrong";
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(message),
                        backgroundColor: Colors.redAccent,
                      ),
                    );
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Failed to start chat: $e')),
                      );
                    }
                    return;
                  }
                } else {
                  // 💡 Navigate directly when conversationId already exists
                  if (context.mounted) {
                    Navigator.of(context).pop();
                    context.go(
                      RouteNames.chatRoom.replaceFirst(
                        ':roomId',
                        conversationId,
                      ),
                    );
                  }
                }
              },
              icon: const Icon(Icons.chat_bubble_outline, size: 16),
              label: const Text('Message Provider'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                minimumSize: isCompact ? const Size(double.infinity, 40) : null,
                padding: const EdgeInsets.symmetric(horizontal: AppDimens.md),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                ),
              ),
            );

            // Dynamic responsive distribution
            if (isCompact) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  providerInfoBlock,
                  if (messageButton != null) ...[
                    const SizedBox(height: AppDimens.md),
                    messageButton,
                  ],
                ],
              );
            }

            // Desktop wide presentation layout
            return Row(
              children: [
                Expanded(child: providerInfoBlock),
                if (messageButton != null) messageButton,
              ],
            );
          })(),
        ],
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Widget? trailing;
  const _InfoRow({required this.label, required this.value, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            '$label :',
            style: const TextStyle(
              fontWeight: FontWeight.w400,
              fontSize: AppDimens.fontLg,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Expanded(
          child:
              trailing ??
              Text(
                value,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: AppDimens.fontLg,
                  color: AppColors.textPrimary,
                ),
              ),
        ),
      ],
    );
  }
}
