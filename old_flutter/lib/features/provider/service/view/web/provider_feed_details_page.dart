import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/extensions/time_ago.dart';
import 'package:service_marketplace_au_frontend/core/extensions/title_case.dart';
import 'package:service_marketplace_au_frontend/core/utils/functions.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/core/utils/validators.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/web/widgets/auth_role_selector.dart';
import 'package:service_marketplace_au_frontend/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/provider/service/model/submit_bid/submit_bid_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/service/model/submit_bid/update_bid_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/service/model/feed_detail/feed_detail_response.dart';
import 'package:service_marketplace_au_frontend/features/provider/service/view/web/widgets/feed_photo_gallery.dart';
import 'package:service_marketplace_au_frontend/features/provider/service/viewmodel/feed_viewmodel.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/page_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/photo_gallery.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/reusable_svg_image.dart';

class ProviderFeedDetailsPage extends ConsumerStatefulWidget {
  final String feedId;
  const ProviderFeedDetailsPage({super.key, required this.feedId});

  @override
  ConsumerState<ProviderFeedDetailsPage> createState() =>
      _ProviderFeedDetailsPageState();
}

class _ProviderFeedDetailsPageState
    extends ConsumerState<ProviderFeedDetailsPage> {
  final _bidAmountController = TextEditingController();
  final _messageController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _bidAmountController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submitBid(MyBid? myBid, bool isUpdating) async {
    if (!_formKey.currentState!.validate()) return;

    final messenger = ScaffoldMessenger.of(context);

    final rawAmount = _bidAmountController.text.trim();
    final priceInCents = double.tryParse(rawAmount) ?? 0;
    final message = _messageController.text.trim();

    final bool success;

    if (isUpdating) {
      success = await ref
          .read(updateBidViewModelProvider.notifier)
          .updateBid(
            request: UpdateBidRequest(
              bidId: myBid!.id,
              price: priceInCents,
              message: message,
            ),
          );
    } else {
      success = await ref
          .read(submitBidViewModelProvider.notifier)
          .submitBid(
            request: SubmitBidRequest(
              jobId: widget.feedId,
              price: priceInCents,
              message: message,
            ),
          );
    }

    if (!mounted) return;

    if (success) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            isUpdating
                ? 'Bid updated successfully!'
                : 'Bid submitted successfully!',
          ),
          backgroundColor: AppColors.success,
        ),
      );
      context.pop();
    } else {
      final errState = isUpdating
          ? ref.read(updateBidViewModelProvider)
          : ref.read(submitBidViewModelProvider);

      String errMsg =
          'Failed to ${isUpdating ? 'update' : 'submit'} bid. Please try again.';

      if (errState.error is DioException) {
        final dioErr = errState.error as DioException;
        final responseData = dioErr.response?.data;

        if (responseData is Map<String, dynamic> &&
            responseData['message'] != null) {
          errMsg = responseData['message'].toString();
        } else if (dioErr.type == DioExceptionType.connectionTimeout ||
            dioErr.type == DioExceptionType.receiveTimeout) {
          errMsg = 'Connection timed out. Please check your network.';
        } else if (dioErr.type == DioExceptionType.connectionError) {
          errMsg = 'No internet connection.';
        } else if (dioErr.message != null && dioErr.message!.isNotEmpty) {
          errMsg = dioErr.message!;
        }
      } else if (errState.error != null) {
        final raw = errState.error.toString();
        errMsg = raw.startsWith('Exception: ') ? raw.substring(11) : raw;
      }

      messenger.showSnackBar(
        SnackBar(content: Text(errMsg), backgroundColor: AppColors.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final jobDetailAsync = ref.watch(feedJobDetailProvider(widget.feedId));
    final submitBidState = ref.watch(submitBidViewModelProvider);
    final updateBidState = ref.watch(updateBidViewModelProvider);
    final isSubmitting = submitBidState.isLoading || updateBidState.isLoading;

    return Padding(
      padding: const EdgeInsets.all(AppDimens.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageBar(title: 'Service Details', onBack: () => context.pop()),
          const SizedBox(height: AppDimens.xl),
          Expanded(
            child: jobDetailAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) =>
                  Center(child: Text('Error: ${err.toString()}')),
              data: (response) {
                if (response == null) {
                  final authState = ref.read(authViewmodelProvider).value;
                  final isAuthenticated = authState?.isAuthenticated ?? false;
                  if (!isAuthenticated) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted) {
                        context.go(
                          RouteNames.login,
                          extra: <String, dynamic>{
                            'initialRole': AuthRole.provider,
                            'redirectTo': RouteNames.providerFeedDetails
                                .replaceFirst(':feedId', widget.feedId),
                          },
                        );
                      }
                    });
                    return const Center(child: CircularProgressIndicator());
                  }
                  return const Center(child: Text('Job not found.'));
                }
                return _buildContent(context, response.data, isSubmitting);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    FeedDetailData data,
    bool isSubmitting,
  ) {
    final myBid = data.myBid;
    final isMobileOrTablet = LayoutUtils.isMobileOrTablet(context);
    final bool isJobInBidding =
        data.status.toLowerCase() == "bidding" ||
        data.status.toLowerCase() == "posted";
    final bool hasExistingBid = myBid != null;
    if (hasExistingBid &&
        _bidAmountController.text.isEmpty &&
        _messageController.text.isEmpty) {
      _bidAmountController.text = myBid.price.toString();
    }
    final sidePanel = (!isJobInBidding && hasExistingBid)
        ? _BidStatusPanel(myBid: myBid)
        : _BidPanel(
            amountController: _bidAmountController,
            messageController: _messageController,
            isSubmitting: isSubmitting,
            isUpdate:
                hasExistingBid, // True if the user already submitted a bid
            onSubmit: () => _submitBid(myBid, hasExistingBid),
          );

    final jobDetailsWidget = isMobileOrTablet
        ? _JobDetailSection(data: data)
        : Expanded(flex: 3, child: _JobDetailSection(data: data));

    final sidePanelWidget = isMobileOrTablet
        ? sidePanel
        : Container(
            constraints: const BoxConstraints(
              minWidth: 240, // Keeps minimum size safe
              maxWidth: 300,
            ),
            child: IntrinsicWidth(child: sidePanel),
          );

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.all(Radius.circular(AppDimens.radiusMd)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimens.lg),
        child: Form(
          key: _formKey,
          child: Flex(
            direction: isMobileOrTablet ? Axis.vertical : Axis.horizontal,
            crossAxisAlignment: CrossAxisAlignment
                .start, // Fixes top alignment perfectly for Web
            mainAxisAlignment: isMobileOrTablet
                ? MainAxisAlignment.start
                : MainAxisAlignment.center,
            spacing: AppDimens.xl,
            children: [
              // If Mobile and job is closed, place status panel first
              if (isMobileOrTablet && hasExistingBid && !isJobInBidding)
                sidePanelWidget,

              jobDetailsWidget,

              // If Web, or if Mobile and job is still in bidding
              if (!isMobileOrTablet || isJobInBidding || !hasExistingBid)
                sidePanelWidget,
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Job Detail Section ───────────────────────────────────────────────────────

class _JobDetailSection extends StatelessWidget {
  final FeedDetailData data;
  const _JobDetailSection({required this.data});

  String _formatTime(String iso) {
    try {
      final dt = DateTime.parse(iso).toLocal();
      final diff = DateTime.now().difference(dt);
      if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
      if (diff.inHours < 24) return '${diff.inHours} hours ago';
      return DateFormat('dd MMM yyyy').format(dt);
    } catch (_) {
      return iso;
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoryName = data.category?.name ?? 'N/A';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppDimens.lg,
      children: [
        if (categoryName.isNotEmpty) _CategoryBadge(label: categoryName),
        Text(
          data.title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        Row(
          spacing: AppDimens.md,
          children: [
            if (data.locationText.isNotEmpty)
              Row(
                spacing: AppDimens.xs,
                children: [
                  const ReusableSvgImage(
                    assetPath: 'assets/icons/location_outline_icon.svg',
                    width: 14,
                    height: 14,
                    color: Color(0xFF717272),
                  ),
                  Text(
                    data.locationText,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF717272),
                    ),
                  ),
                ],
              ),
            Row(
              spacing: AppDimens.xs,
              children: [
                const Icon(
                  Icons.access_time,
                  size: 14,
                  color: Color(0xFF717272),
                ),
                Text(
                  data.createdAt.timeAgo,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF717272),
                  ),
                ),
              ],
            ),
            Row(
              spacing: AppDimens.xs,
              children: [
                const Icon(
                  Icons.calendar_month,
                  size: 14,
                  color: Color(0xFF717272),
                ),
                Text(
                  data.serviceDuration.toTitleCaseFromSnake,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF717272),
                  ),
                ),
              ],
            ),
          ],
        ),
        const Divider(color: Color(0xFFD9D9D9)),
        const Text(
          'Task Description',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        Text(
          data.description,
          style: const TextStyle(
            fontSize: 14,
            color: AppColors.textSecondary,
            height: 1.6,
          ),
        ),
        if (data.photos.isNotEmpty) ...[
          const Divider(color: Color(0xFFD9D9D9)),
          const Text(
            'Photos',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          PhotoGallery(imageUrls: data.photos.map((p) => p.fileUrl).toList()),
        ],
        const Divider(color: Color(0xFFD9D9D9)),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  currencyFormat(data.currency, data.budgetPrice),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                const Text(
                  'Budget',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            if (data.postedBy.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'Posted by',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    data.postedBy,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

// ─── Bid Panel ────────────────────────────────────────────────────────────────

class _BidPanel extends StatelessWidget {
  final TextEditingController amountController;
  final TextEditingController messageController;
  final bool isSubmitting;
  final bool isUpdate;
  final VoidCallback onSubmit;

  const _BidPanel({
    required this.amountController,
    required this.messageController,
    required this.isSubmitting,
    required this.isUpdate,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = LayoutUtils.isMobileOrTablet(context);
    return Container(
      width: isMobile ? double.infinity : null,
      padding: const EdgeInsets.all(AppDimens.lg),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppDimens.md,
        children: [
          Text(
            isUpdate ? 'Update Bid' : 'Make a Bid',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const Divider(color: AppColors.divider),
          const Text(
            'Your Bid Amount',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
          TextFormField(
            controller: amountController,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
            ],
            decoration: InputDecoration(
              hintText: 'e.g. \$125',
              hintStyle: const TextStyle(color: AppColors.textHint),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppDimens.md,
                vertical: AppDimens.sm,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                borderSide: const BorderSide(color: AppColors.divider),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                borderSide: const BorderSide(color: AppColors.divider),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                borderSide: const BorderSide(color: AppColors.primary),
              ),
            ),
            validator: Validators.budget,
          ),
          const Text(
            'Message to Client',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
          TextFormField(
            controller: messageController,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: 'Write a message...',
              hintStyle: const TextStyle(color: AppColors.textHint),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.all(AppDimens.md),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                borderSide: const BorderSide(color: AppColors.divider),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                borderSide: const BorderSide(color: AppColors.divider),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                borderSide: const BorderSide(color: AppColors.primary),
              ),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter a message';
              }
              return null;
            },
          ),
          const SizedBox(height: AppDimens.sm),
          PrimaryButton(
            label: isUpdate ? 'Update Bid' : 'Submit Bid',
            isLoading: isSubmitting,
            postIcon: Icons.arrow_forward,
            onPressed: onSubmit,
          ),
        ],
      ),
    );
  }
}

// ─── Bid Status Panel ─────────────────────────────────────────────────────────

class _BidStatusPanel extends StatelessWidget {
  final MyBid myBid;
  const _BidStatusPanel({required this.myBid});

  String _statusLabel(String status) {
    switch (status) {
      case 'submitted':
        return 'Bidding';
      case 'accepted':
        return 'Accepted';
      case 'declined':
        return 'Declined';
      default:
        return status[0].toUpperCase() + status.substring(1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = LayoutUtils.isMobileOrTablet(context);
    return Container(
      width: isMobile ? double.infinity : null,
      padding: const EdgeInsets.all(AppDimens.lg),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppDimens.md,
        children: [
          _StatusBadge(label: _statusLabel(myBid.status), status: myBid.status),
          const Text(
            'Your Bid Amount',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          Text(
            '\$${myBid.price}',
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String label;
  final String status;
  const _StatusBadge({required this.label, required this.status});

  @override
  Widget build(BuildContext context) {
    final isDeclined = status == 'declined';
    final isAccepted = status == 'accepted';

    final bg = isDeclined
        ? Colors.transparent
        : isAccepted
        ? const Color(0xFF22C55E).withValues(alpha: 0.12)
        : const Color(0xFFEB9229);
    final textColor = isDeclined
        ? const Color(0xFFEF4444)
        : isAccepted
        ? const Color(0xFF16A34A)
        : Colors.white;
    final border = isDeclined
        ? Border.all(color: const Color(0xFFEF4444), width: 1.5)
        : null;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.md,
        vertical: AppDimens.xs,
      ),
      decoration: BoxDecoration(
        color: bg,
        border: border,
        borderRadius: BorderRadius.circular(AppDimens.radiusXl),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }
}

// ─── Category Badge ───────────────────────────────────────────────────────────

class _CategoryBadge extends StatelessWidget {
  final String label;
  const _CategoryBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.sm,
        vertical: AppDimens.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AppDimens.radiusSm),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: AppColors.accent,
        ),
      ),
    );
  }
}
