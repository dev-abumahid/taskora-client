import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/core/utils/functions.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/model/get_bids_list/get_bids_list_response_data.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/viewmodel/bids_list_viewmodel.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/view/web/dialog/accept_offer_stud.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/model/patch_decline_bid/patch_decline_bid_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/model/post_select_bid/post_select_bid_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/viewmodel/accept_offer_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/seeker/posted_tasks/viewmodel/requested_services_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/page_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/profile_pic.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/star_rating.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_paginated_listview.dart';

class BidsPage extends ConsumerStatefulWidget {
  final String jobId;
  const BidsPage({super.key, required this.jobId});

  @override
  ConsumerState<BidsPage> createState() => _BidsPageState();
}

class _BidsPageState extends ConsumerState<BidsPage> {
  @override
  Widget build(BuildContext context) {
    final bidsState = ref.watch(paginatedBidsProvider(widget.jobId));

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 30,
        children: [
          PageBar(
            title: "Bids",
            onBack: () {
              context.pop();
            },
          ),
          Expanded(
            child: bidsState.when(
              data: (bidsPaginationState) {
                if (bidsPaginationState.items.isEmpty) {
                  return const Center(
                    child: Text("No bids found for this job."),
                  );
                }

                final notifier = ref.read(
                  paginatedBidsProvider(widget.jobId).notifier,
                );

                return CustomPaginatedListView<BidsItem>(
                  items: bidsPaginationState.items,
                  hasMore: !bidsPaginationState.hasReachedMax,
                  isLoadingMore: bidsPaginationState.isLoadingMore,
                  onLoadMore: () => notifier.fetchNextPage(),
                  itemBuilder: (context, item) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: _BidsInfo(item: item),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) =>
                  Center(child: Text("Error loading bids: $err")),
            ),
          ),
        ],
      ),
    );
  }
}

class _BidsInfo extends ConsumerStatefulWidget {
  final BidsItem item;
  const _BidsInfo({super.key, required this.item});

  @override
  ConsumerState<_BidsInfo> createState() => _BidsInfoState();
}

class _BidsInfoState extends ConsumerState<_BidsInfo> {
  bool _isSelecting = false;

  Future<void> _handleAcceptOffer(BuildContext context) async {
    if (_isSelecting) return;
    setState(() => _isSelecting = true);

    try {
      final response = await ref.read(bidsListViewModelProvider.notifier).selectBid(
        request: PostSelectBidRequest(
          jobID: widget.item.job.id,
          bidID: widget.item.id,
        ),
      );

      if (response.success != true) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                response.message.isNotEmpty
                    ? response.message
                    : "Failed to select bidder.",
              ),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
        return;
      }
    } on DioException catch (e) {
      final data = e.response?.data;
      String msg = "Failed to select bidder.";
      if (data is Map && data['message'] != null) {
        msg = data['message'].toString();
      } else if (e.message != null && e.message!.isNotEmpty) {
        msg = e.message!;
      }

      if (!msg.toLowerCase().contains('already been selected')) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(msg),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
        return;
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error: $e"),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
      return;
    } finally {
      if (mounted) {
        setState(() => _isSelecting = false);
      }
    }

    if (!context.mounted) return;
    _showAcceptDialog(context);
  }

  @override
  Widget build(BuildContext context) {
    // Determine screen size (Standard mobile breakpoint is usually < 600 or 768 px)
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isMobile = screenWidth < 768;

    if (isMobile) {
      return _buildMobileLayout(context);
    } else {
      return _buildDesktopLayout(context);
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // MOBILE LAYOUT: Compact profile pic, consolidated metadata column, 3-dot actions,
  // and full-width Accept & Status badge block at bottom.
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildMobileLayout(BuildContext context) {
    final item = widget.item;

    return Container(
      padding: const EdgeInsets.all(AppDimens.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: const [
          BoxShadow(
            color: Color(0x407E7E7E),
            offset: Offset(0, 0),
            blurRadius: 9.2,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Reduced profile pic size
              ProfilePic(
                imageUrl: item.provider.avatarUrl ?? "",
                placeholder: item.provider.name.isEmpty
                    ? (item.provider.email ?? 'U')
                    : item.provider.name,
                width: 60,
                height: 60,
                imageCircular: true,
              ),
              const SizedBox(width: AppDimens.md),

              // Combined vertical details column (Name, Rating, Email, Phone)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            item.provider.name,
                            style: const TextStyle(
                              fontSize: AppDimens.fontLg,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (item.unreadMessageCount > 0) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: const BoxDecoration(
                              color: AppColors.error,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              item.unreadMessageCount.toString(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppDimens.xs,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.accent,
                            borderRadius: BorderRadius.circular(
                              AppDimens.radiusSm,
                            ),
                          ),
                          child: Text(
                            item.provider.avgRating.toStringAsFixed(1),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: AppDimens.fontXs,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        StarRating(rating: item.provider.avgRating, size: 14),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.email_outlined,
                          size: 14,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            item.provider.email ?? "No email provided",
                            style: const TextStyle(
                              fontSize: AppDimens.fontSm,
                              color: AppColors.textSecondary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Pop-up Menu containing consolidated mobile actions (Message + Delete)
              PopupMenuButton<String>(
                onSelected: (value) async {
                  if (value == 'message') {
                    _sendMessage(context);
                  } else if (value == 'delete') {
                    _deleteBid(context);
                  }
                },
                icon: const Icon(
                  Icons.more_vert,
                  color: AppColors.textSecondary,
                ),
                itemBuilder: (BuildContext context) => [
                  const PopupMenuItem<String>(
                    value: 'message',
                    child: Row(
                      children: [
                        Icon(
                          Icons.mail_outline_rounded,
                          color: AppColors.textPrimary,
                        ),
                        SizedBox(width: 8),
                        Text('Send Message'),
                      ],
                    ),
                  ),
                  const PopupMenuDivider(),
                  const PopupMenuItem<String>(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_forever_outlined, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Delete Bid', style: TextStyle(color: Colors.red)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppDimens.lg),

          // Accept button & Status side-by-side filling complete width
          Row(
            children: [
              Expanded(
                child: PrimaryButton(
                  label: "Accept Offer",
                  isLoading: _isSelecting,
                  onPressed: () => _handleAcceptOffer(context),
                  height: 44,
                ),
              ),
              const SizedBox(width: AppDimens.md),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.md,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color.fromRGBO(232, 232, 232, 1),
                  borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      currencyFormat(item.currency, item.offerPrice),
                      style: const TextStyle(
                        fontSize: AppDimens.fontSmMd,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.job.isLongTerm ? "Long Term" : "One Time",
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // DESKTOP LAYOUT: Original row-based layout (wide elements, full actions)
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildDesktopLayout(BuildContext context) {
    final item = widget.item;

    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: AppDimens.mdLg,
        horizontal: AppDimens.lg,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: const [
          BoxShadow(
            color: Color(0x407E7E7E),
            offset: Offset(0, 0),
            blurRadius: 9.2,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Row(
        spacing: 40,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProfilePic(
            imageUrl: item.provider.avatarUrl ?? "",
            placeholder: item.provider.name.isEmpty
                ? (item.provider.email ?? 'U')
                : item.provider.name,
            width: 164,
            height: 164,
            imageCircular: true,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppDimens.md,
              children: [
                Row(
                  spacing: AppDimens.md,
                  children: [
                    Text(
                      item.provider.name,
                      style: const TextStyle(
                        fontSize: AppDimens.fontXl3,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (item.unreadMessageCount > 0)
                      Container(
                        width: 24,
                        height: 24,
                        decoration: const BoxDecoration(
                          color: AppColors.error,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            item.unreadMessageCount.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: AppDimens.fontXs,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                Row(
                  spacing: AppDimens.md,
                  children: [
                    const Icon(Icons.email_outlined),
                    Text(item.provider.email ?? "No email provided"),
                  ],
                ),
                Row(
                  spacing: AppDimens.md,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimens.sm,
                        vertical: AppDimens.xxs,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                      ),
                      child: Text(
                        item.provider.avgRating.toStringAsFixed(1),
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    StarRating(rating: item.provider.avgRating, maxStars: 5),
                  ],
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Flexible(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 240),
                        child: PrimaryButton(
                          label: "Accept Offer",
                          isLoading: _isSelecting,
                          onPressed: () => _handleAcceptOffer(context),
                          width: double.infinity,
                          height: 40,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppDimens.md),
                    Flexible(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 240),
                        child: PrimaryButton(
                          label: "Send Message",
                          onPressed: () => _sendMessage(context),
                          width: double.infinity,
                          height: 40,
                          isOutlined: true,
                          textColor: AppColors.textSecondary,
                          borderSide: const BorderSide(
                            color: AppColors.cardBorder,
                            width: 1,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppDimens.md),
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8E8E8),
                        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                      ),
                      child: IconButton(
                        onPressed: () => _deleteBid(context),
                        icon: const Icon(Icons.delete_forever_outlined),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimens.md,
                        vertical: AppDimens.sm,
                      ),
                      decoration: BoxDecoration(
                        color: const Color.fromRGBO(232, 232, 232, 1),
                        borderRadius: BorderRadius.circular(
                          AppDimens.radiusMd,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            currencyFormat(item.currency, item.offerPrice),
                            style: const TextStyle(
                              fontSize: AppDimens.fontXl,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: AppDimens.xs),
                          Text(
                            item.job.isLongTerm
                                ? "For Long Term"
                                : "For One Time",
                            style: const TextStyle(
                              fontSize: AppDimens.fontSmMd,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Helper actions to deduplicate logic between web & mobile subviews
  void _showAcceptDialog(BuildContext context) async {
    final item = widget.item;
    final res = await showAcceptBidOfferDialog(
      context,
      isLongTerm: item.job.isLongTerm,
      jobId: item.job.id,
      taskTitle: item.job.title,
      taskLocation: item.job.location,
      taskDuration: item.job.serviceDuration,
      taskCategory: item.job.category,
      taskOffer: item.offerPrice,
      providerId: item.id,
      providerName: item.provider.name,
      providerEmail: item.provider.email ?? "",
      providerPhone: item.provider.phone ?? "",
      providerRating: item.provider.avgRating,
      providerImageUrl: item.provider.avatarUrl,
      currency: item.currency,
    );

    if (res == true && context.mounted) {
      ref.invalidate(paginatedRequestedServicesProvider('bidding'));
      ref.read(paginatedRequestedServicesProvider('bidding').notifier).refresh();
      context.go(RouteNames.bidding);
    }
  }

  void _sendMessage(BuildContext context) async {
    final item = widget.item;
    if (item.conversationId != null) {
      context.go(
        RouteNames.chatRoom.replaceFirst(':roomId', item.conversationId!),
      );
    } else {
      try {
        final response = await ref
            .read(bidsListViewModelProvider.notifier)
            .createConversation(
              recipientId: item.provider.id,
              body: "Hi, I'm interested in your bid for ${item.job.title}",
              jobId: item.job.id,
            );
        if (context.mounted) {
          context.go(RouteNames.chatRoom.replaceFirst(':roomId', response.id));
        }
      } on DioException catch (e) {
        String message = e.response?.data['message'] ?? "Something went wrong";
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Failed to start conversation: $e")),
          );
        }
      }
    }
  }

  void _deleteBid(BuildContext context) async {
    final item = widget.item;
    try {
      await ref
          .read(bidsListViewModelProvider.notifier)
          .declineBidder(request: PatchDeclineBidRequest(bidID: item.id));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Bid declined successfully")),
        );
        ref.read(bidsListViewModelProvider.notifier).refresh(item.job.id);
      }
    } on DioException catch (e) {
      String message = e.response?.data['message'] ?? "Something went wrong";
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    }
  }
}
