import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/provider/booking/model/booking_detail.dart';
import 'package:service_marketplace_au_frontend/features/provider/booking/model/booking_list_item.dart';
import 'package:service_marketplace_au_frontend/features/provider/booking/viewmodel/booking_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/page_bar.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/features/chat/viewmodel/chat_repository.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/photo_gallery.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Root page
// ─────────────────────────────────────────────────────────────────────────────
class ProviderBookingsPage extends StatelessWidget {
  const ProviderBookingsPage({super.key});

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
  List<BookingListItem> _items = [];
  bool _loading = true;
  bool _isLoadingMore = false;
  String? _error;

  final ScrollController _horizontalScrollController = ScrollController();
  final ScrollController _verticalScrollController = ScrollController();

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _verticalScrollController.addListener(_onVerticalScroll);
    Future.microtask(() => _load());
  }

  @override
  void dispose() {
    _horizontalScrollController.dispose();
    _verticalScrollController.dispose();
    super.dispose();
  }

  void _onVerticalScroll() {
    final notifier = ref.read(bookingViewModelProvider.notifier);
    if (!notifier.hasMore || _isLoadingMore || _loading) return;

    final maxScroll = _verticalScrollController.position.maxScrollExtent;
    final currentScroll = _verticalScrollController.position.pixels;

    // Trigger loadMore when user scrolls near the end
    if (maxScroll - currentScroll <= 300) {
      _loadMore();
    }
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final items = await ref
          .read(bookingViewModelProvider.notifier)
          .getBookings(status: widget.status);
      if (mounted) setState(() => _items = items);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loadMore() async {
    if (_isLoadingMore) return;
    setState(() => _isLoadingMore = true);

    try {
      await ref.read(bookingViewModelProvider.notifier).loadMoreBookings();
      final updatedItems = ref.read(bookingViewModelProvider).value ?? [];
      if (mounted) {
        setState(() => _items = updatedItems);
      }
    } catch (_) {
      // Retain current items on error
    } finally {
      if (mounted) setState(() => _isLoadingMore = false);
    }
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
            Text(
              'Failed to load bookings.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppDimens.sm),
            OutlinedButton(onPressed: _load, child: const Text('Retry')),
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

    const _headerStyle = TextStyle(
      fontWeight: FontWeight.w600,
      fontSize: AppDimens.fontSm,
      color: Color(0xFF374151),
    );
    const _cellStyle = TextStyle(fontSize: AppDimens.fontSm);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFEBF0FA)),
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Dynamic width calculation: scale to available screen width, min boundary of 900
          final double computedWidth = constraints.maxWidth > 900
              ? constraints.maxWidth
              : 900;

          Widget headerRow() => Container(
            width: computedWidth,
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.lg,
              vertical: AppDimens.md,
            ),
            color: const Color(0xFFF9FAFB),
            child: const Row(
              children: [
                Expanded(flex: 2, child: Text('Client', style: _headerStyle)),
                Expanded(flex: 2, child: Text('Category', style: _headerStyle)),
                Expanded(flex: 2, child: Text('Duration', style: _headerStyle)),
                Expanded(flex: 2, child: Text('Status', style: _headerStyle)),
                Expanded(flex: 2, child: Text('Details', style: _headerStyle)),
              ],
            ),
          );

          Widget dataRow(BookingListItem item) => SizedBox(
            width: computedWidth,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimens.lg,
                vertical: AppDimens.md,
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(item.clientName ?? 'N/A', style: _cellStyle),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(item.categoryName ?? 'N/A', style: _cellStyle),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      item.durationMonths != null
                          ? '${item.durationMonths} Month'
                          : 'N/A',
                      style: _cellStyle,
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
          );

          return RawScrollbar(
            controller: _verticalScrollController,
            thumbVisibility: true,
            trackVisibility: true,
            thickness: 6,
            radius: const Radius.circular(AppDimens.radiusMd),
            child: Scrollbar(
              controller: _horizontalScrollController,
              thumbVisibility: true,
              trackVisibility: true,
              notificationPredicate: (notif) => notif.depth == 1,
              child: SingleChildScrollView(
                controller: _horizontalScrollController,
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: computedWidth,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      headerRow(),
                      const Divider(height: 1, color: Color(0xFFEBF0FA)),
                      Expanded(
                        child: ListView.separated(
                          controller: _verticalScrollController,
                          itemCount: _items.length + (_isLoadingMore ? 1 : 0),
                          separatorBuilder: (_, __) => const Divider(
                            height: 1,
                            color: Color(0xFFEBF0FA),
                          ),
                          itemBuilder: (_, i) {
                            if (i >= _items.length) {
                              return const Padding(
                                padding: EdgeInsets.all(AppDimens.md),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            }
                            return dataRow(_items[i]);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _openDetail(BuildContext context, BookingListItem item) {
    showDialog<void>(
      context: context,
      builder: (_) =>
          _BookingDetailDialog(bookingId: item.id, onActionDone: _load),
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
  final VoidCallback onActionDone;

  const _BookingDetailDialog({
    required this.bookingId,
    required this.onActionDone,
  });

  @override
  ConsumerState<_BookingDetailDialog> createState() =>
      _BookingDetailDialogState();
}

class _BookingDetailDialogState extends ConsumerState<_BookingDetailDialog> {
  BookingDetail? _detail;
  bool _loading = true;
  bool _actionLoading = false;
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
          .read(bookingViewModelProvider.notifier)
          .getBookingDetail(widget.bookingId);
      if (mounted) setState(() => _detail = detail);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _approve() async {
    setState(() => _actionLoading = true);
    try {
      final ok = await ref
          .read(bookingViewModelProvider.notifier)
          .approveBooking(widget.bookingId);
      if (!mounted) return;
      if (ok) {
        Navigator.of(context).pop();
        widget.onActionDone();
      } else {
        _showSnack('Failed to approve booking. Please try again.');
      }
      context.pop();
    } on DioException catch (e) {
      if (!mounted) return;
      String message =
          e.response?.data['message'] ??
          'Failed to approve booking. Please try again.';
      _showSnack(message);
      context.pop();
    } catch (e) {
      if (!mounted) return;
      _showSnack('Failed to approve booking. Please try again.');
      context.pop();
    } finally {
      if (mounted) setState(() => _actionLoading = false);
    }
  }

  Future<void> _reject() async {
    setState(() => _actionLoading = true);
    try {
      final ok = await ref
          .read(bookingViewModelProvider.notifier)
          .rejectBooking(widget.bookingId);
      if (!mounted) return;
      if (ok) {
        Navigator.of(context).pop();
        widget.onActionDone();
      } else {
        _showSnack('Failed to reject booking. Please try again.');
      }
      context.pop();
    } on DioException catch (e) {
      if (!mounted) return;
      String message =
          e.response?.data['message'] ??
          'Failed to reject booking. Please try again.';
      _showSnack(message);
      context.pop();
    } catch (e) {
      if (!mounted) return;
      _showSnack('Failed to reject booking. Please try again.');
      context.pop();
    } finally {
      if (mounted) setState(() => _actionLoading = false);
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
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
                    color: AppColors.textSecondary,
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
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(AppDimens.lg),
                      child: _DetailBody(detail: _detail!),
                    ),
            ),
            // Footer buttons (only if pending / approvable)
            if (!_loading &&
                _error == null &&
                _detail != null &&
                _detail!.isPending) ...[
              const Divider(height: 1, color: AppColors.divider),
              Padding(
                padding: const EdgeInsets.all(AppDimens.lg),
                child: Row(
                  spacing: AppDimens.md,
                  children: [
                    // Reject
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _actionLoading ? null : _reject,
                        icon: const Icon(Icons.close, size: 18),
                        label: const Text('Reject'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.error,
                          side: const BorderSide(color: AppColors.error),
                          minimumSize: const Size.fromHeight(48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppDimens.radiusMd,
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Approve
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _actionLoading ? null : _approve,
                        icon: _actionLoading
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.check, size: 18),
                        label: const Text('Approve'),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF2E7D32),
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppDimens.radiusMd,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Detail body content
// ─────────────────────────────────────────────────────────────────────────────
class _DetailBody extends StatelessWidget {
  final BookingDetail detail;
  const _DetailBody({required this.detail});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppDimens.md,
      children: [
        // Description and Message Seeker Button
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (detail.description != null && detail.description!.isNotEmpty)
              const Text(
                'Description',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: AppDimens.fontMd,
                  color: AppColors.textPrimary,
                ),
              )
            else
              const SizedBox.shrink(),
            _MessageSeekerButton(detail: detail),
          ],
        ),
        if (detail.description != null && detail.description!.isNotEmpty)
          Text(
            detail.description!,
            style: const TextStyle(
              fontSize: AppDimens.fontMd,
              color: AppColors.textSecondary,
            ),
          ),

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
        _InfoRow(
          label: 'Status',
          value: '',
          trailing: Align(
            alignment: Alignment.centerLeft,
            child: _StatusBadge(status: detail.status),
          ),
        ),
        if (detail.clientName != null)
          _InfoRow(label: 'Client', value: detail.clientName!),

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
          PhotoGallery(imageUrls: detail.photoUrls),

          // Wrap(
          //   spacing: AppDimens.sm,
          //   runSpacing: AppDimens.sm,
          //   children: detail.photoUrls
          //       .map(
          //         (url) => ClipRRect(
          //           borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          //           child: Image.network(
          //             url,
          //             width: 140,
          //             height: 100,
          //             fit: BoxFit.cover,
          //             errorBuilder: (_, __, ___) => Container(
          //               width: 140,
          //               height: 100,
          //               color: AppColors.divider,
          //               child: const Icon(
          //                 Icons.broken_image_outlined,
          //                 color: AppColors.textHint,
          //               ),
          //             ),
          //           ),
          //         ),
          //       )
          //       .toList(),
          // ),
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
              fontWeight: FontWeight.w600,
              fontSize: AppDimens.fontMd,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        Expanded(
          child:
              trailing ??
              Text(
                value,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: AppDimens.fontMd,
                  color: AppColors.textPrimary,
                ),
              ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Message Seeker Button
// ─────────────────────────────────────────────────────────────────────────────
class _MessageSeekerButton extends ConsumerStatefulWidget {
  final BookingDetail detail;
  const _MessageSeekerButton({required this.detail});

  @override
  ConsumerState<_MessageSeekerButton> createState() =>
      _MessageSeekerButtonState();
}

class _MessageSeekerButtonState extends ConsumerState<_MessageSeekerButton> {
  bool _isLoading = false;

  Future<void> _handlePress() async {
    if (widget.detail.conversationId != null &&
        widget.detail.conversationId!.isNotEmpty) {
      Navigator.of(context).pop();
      context.go(
        RouteNames.providerChatRoom.replaceFirst(
          ':roomId',
          widget.detail.conversationId!,
        ),
      );
      return;
    }

    final clientId = widget.detail.clientId;
    if (clientId == null || clientId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Cannot start chat: Seeker ID or Conversation ID is missing.',
          ),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final repo = ref.read(conversationRepositoryProvider);
      final response = await repo.createConversation(
        recipientId: clientId,
        body: "Hi, I have a message regarding my booking.",
      );
      if (mounted) {
        Navigator.of(context).pop();
        context.go(
          RouteNames.providerChatRoom.replaceFirst(':roomId', response.id),
        );
      }
    } on DioException catch (e) {
      String message = e.response?.data['message'] ?? "Something went wrong";
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to start chat: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: _isLoading ? null : _handlePress,
      icon: _isLoading
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : const Icon(Icons.chat_bubble_outline, size: 16),
      label: const Text('Message Seeker'),
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: AppDimens.md),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        ),
      ),
    );
  }
}
