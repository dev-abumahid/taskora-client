import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/payment/model/get_payment_services/get_payment_services_response_data.dart';
import 'package:service_marketplace_au_frontend/features/payment/model/get_payment_status_count/get_payment_status_count_request.dart';
import 'package:service_marketplace_au_frontend/features/payment/model/get_payment_status_count/get_payment_status_count_response_data.dart';
import 'package:service_marketplace_au_frontend/features/payment/view/web/dialog/basic_contract_form_dialog.dart';
import 'package:service_marketplace_au_frontend/features/payment/viewmodel/payment_service_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/payment/view/web/dialog/refunded_service_details.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/view/web/dialog/make_payment.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/viewmodel/accept_offer_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/page_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/service_info.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_paginated_listview.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/profile_pic.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/star_rating.dart';

class PaymentPage extends ConsumerStatefulWidget {
  const PaymentPage({super.key});

  @override
  ConsumerState<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends ConsumerState<PaymentPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this)
      ..addListener(() {
        if (!_tabController.indexIsChanging) {
          setState(() {});
        }
      });
  }

  String get _currentStatus {
    const statuses = ['all', 'due', 'paid', 'refunded'];
    return statuses[_tabController.index];
  }

  void _fetchPayments() {
    ref
        .read(paginatedPaymentServicesProvider(_currentStatus).notifier)
        .refresh();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final paymentState = ref.watch(
      paginatedPaymentServicesProvider(_currentStatus),
    );

    return Padding(
      padding: const EdgeInsets.all(AppDimens.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppDimens.xl,
        children: [
          const PageBar(title: "Payments"),
          Expanded(
            child: FutureBuilder(
              future: ref
                  .read(paymentServiceViewModelProvider.notifier)
                  .getStatusCount(request: GetPaymentStatusCountRequest()),
              builder: (context, snapshot) {
                final counts = snapshot.data?.data;
                return _buildContent(paymentState, counts);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(
    AsyncValue<PaymentPaginationState> state,
    GetPaymentStatusCountResponseData? counts,
  ) {
    return Column(
      children: [
        _PaymentTabs(controller: _tabController, counts: counts),
        const SizedBox(height: AppDimens.lg),
        Expanded(
          child: state.when(
            data: (paginationState) => PaymentsList(
              items: paginationState.items
                  .cast<ServicePaymentInfoItem>()
                  .toList(),
              hasMore: !paginationState.hasReachedMax,
              isLoadingMore: paginationState.isLoadingMore,
              onLoadMore: () => ref
                  .read(
                    paginatedPaymentServicesProvider(_currentStatus).notifier,
                  )
                  .fetchNextPage(),
              onRefresh: _fetchPayments,
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => Center(child: Text("Error: $err")),
          ),
        ),
      ],
    );
  }
}

class _PaymentTabs extends StatelessWidget {
  final TabController controller;
  final GetPaymentStatusCountResponseData? counts;

  const _PaymentTabs({required this.controller, this.counts});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFEBF0FA),
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
      ),
      child: TabBar(
        controller: controller,
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        labelPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: AppDimens.xs,
        ),
        indicatorColor: AppColors.primary,
        indicatorSize: TabBarIndicatorSize.tab,
        labelStyle: const TextStyle(
          fontSize: AppDimens.fontLg,
          fontWeight: FontWeight.w600,
          color: Color(0xFF0E0E0E),
        ),
        unselectedLabelStyle: const TextStyle(
          color: Color(0xFF0E0E0E),
          fontSize: AppDimens.fontLg,
          fontWeight: FontWeight.w500,
        ),
        tabs: [
          _TabWithNumber(title: 'All', number: counts?.all ?? 0),
          _TabWithNumber(title: 'Due', number: counts?.due ?? 0),
          _TabWithNumber(title: 'Paid', number: counts?.paid ?? 0),
          _TabWithNumber(title: 'Refunded', number: counts?.refunded ?? 0),
        ],
      ),
    );
  }
}

class _TabWithNumber extends StatelessWidget {
  final String title;
  final int number;

  const _TabWithNumber({required this.title, required this.number});

  @override
  Widget build(BuildContext context) {
    return Tab(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppDimens.md,
        children: [
          Text(title),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.md,
              vertical: 5,
            ),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(AppDimens.radiusXl * 2),
            ),
            child: Text(
              number.toString(),
              style: TextStyle(
                color: Colors.white,
                fontSize: AppDimens.fontMd,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PaymentsList extends StatelessWidget {
  final List<ServicePaymentInfoItem> items;
  final bool hasMore;
  final bool isLoadingMore;
  final Future<void> Function() onLoadMore;
  final VoidCallback? onRefresh;

  const PaymentsList({
    super.key,
    required this.items,
    required this.hasMore,
    required this.isLoadingMore,
    required this.onLoadMore,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const Center(child: Text("No payments found."));
    }
    return CustomPaginatedListView<ServicePaymentInfoItem>(
      items: items,
      hasMore: hasMore,
      isLoadingMore: isLoadingMore,
      onLoadMore: onLoadMore,
      itemBuilder: (context, item) {
        return Padding(
          padding: const EdgeInsets.only(bottom: AppDimens.md),
          child: _ServiceDetail(item: item, onRefresh: onRefresh),
        );
      },
    );
  }
}

class _ServiceDetail extends StatelessWidget {
  final ServicePaymentInfoItem item;
  final VoidCallback? onRefresh;

  const _ServiceDetail({required this.item, this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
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
        spacing: 24,
        children: [
          ServiceListItemInfo(
            status: item.paymentStatus ?? "Not Paid",
            title: item.title,
            createdAt: item.createdAt,
            locationText: item.locationText,
            budgetPrice: item.acceptedOfferPrice?.toDouble() ?? 0,
            categoryName: item.category['name'] ?? "General",
            description: item.description,
            currency: item.currency,
          ),
          if (item.selectedProviderInfo != null) ...[
            const Divider(),
            _ProviderActionSection(item: item, onRefresh: onRefresh),
          ],
        ],
      ),
    );
  }
}

class _ProviderActionSection extends ConsumerStatefulWidget {
  final ServicePaymentInfoItem item;
  final VoidCallback? onRefresh;

  const _ProviderActionSection({required this.item, this.onRefresh});

  @override
  ConsumerState<_ProviderActionSection> createState() =>
      _ProviderActionSectionState();
}

class _ProviderActionSectionState extends ConsumerState<_ProviderActionSection> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final isCompact = LayoutUtils.isMobileOrTablet(context);

    return Flex(
      direction: isCompact ? Axis.vertical : Axis.horizontal,
      crossAxisAlignment: isCompact
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      spacing: AppDimens.md,
      children: [
        Row(
          spacing: 18,
          children: [
            ProfilePic(
              imageUrl: widget.item.selectedProviderInfo?.avatarUrl ?? "",
              placeholder:
                  widget.item.selectedProviderInfo?.businessName ?? "N/A",
              width: 40,
              height: 40,
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  spacing: 12,
                  children: [
                    Text(
                      widget.item.selectedProviderInfo?.businessName ?? "N/A",
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: AppDimens.fontMd,
                        color: Color(0xFF0E0E0E),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    StarRating(
                      rating:
                          widget.item.selectedProviderInfo?.avgRating ?? 0.0,
                      maxStars: 5,
                    ),
                  ],
                ),
                Text(
                  widget.item.selectedProviderInfo?.categoryNames.isNotEmpty ==
                          true
                      ? widget.item.selectedProviderInfo!.categoryNames.first
                      : '',
                  style: const TextStyle(
                    fontSize: AppDimens.fontSm,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ],
        ),
        if (!isCompact) const Spacer(),
        if (widget.item.paymentStatus == "pending")
          PrimaryButton(
            width: isCompact ? double.infinity : 180,
            height: 44,
            label: "Pay Now",
            isLoading: _isLoading,
            onPressed: () async {
              if (_isLoading) return;

              double paymentAmount =
                  widget.item.acceptedOfferPrice?.toDouble() ?? 0;
              bool canProceedToPayment = true;

              if (widget.item.isLongTerm) {
                if (!widget.item.hasContract) {
                  final double? contractDeposit =
                      await showBasicContractOfferDialog(
                    context,
                    isLongTerm: widget.item.isLongTerm,
                    jobId: widget.item.id,
                    taskTitle: widget.item.title,
                    taskLocation: widget.item.locationText,
                    taskDuration: widget.item.duration,
                    taskCategory: widget.item.category['name'] ?? "General",
                    taskOffer: widget.item.acceptedOfferPrice?.toDouble() ?? 0,
                    currency: widget.item.currency,
                  );

                  if (contractDeposit != null && contractDeposit > 0) {
                    paymentAmount = contractDeposit;
                    canProceedToPayment = true;
                  } else {
                    canProceedToPayment = false;
                  }
                } else if (widget.item.contractDeposit != null &&
                    widget.item.contractDeposit! > 0) {
                  // Contract deposit already fetched simultaneously with my-request-payments
                  paymentAmount = widget.item.contractDeposit!;
                  canProceedToPayment = true;
                  debugPrint(
                    'Web: Using prefetched contractDeposit: $paymentAmount for ${widget.item.id}',
                  );
                } else {
                  // Fallback: not in model, fetch via GET /api/jobs/{id}/contract with in-button loading
                  setState(() {
                    _isLoading = true;
                  });
                  try {
                    final contractRes = await ref
                        .read(acceptOfferViewModelProvider.notifier)
                        .getJobContract(jobId: widget.item.id);

                    if (contractRes.success &&
                        contractRes.data != null &&
                        contractRes.data!.depositAmount > 0) {
                      paymentAmount = contractRes.data!.depositAmount;
                      debugPrint(
                        'Web: Fallback fetched contract deposit: $paymentAmount for ${widget.item.id}',
                      );
                    }
                  } catch (e) {
                    debugPrint("Web: Failed to fetch contract fallback: $e");
                  } finally {
                    if (mounted) {
                      setState(() {
                        _isLoading = false;
                      });
                    }
                  }
                }
              }

              if (canProceedToPayment && context.mounted) {
                await showMakePaymentDialog(
                  context,
                  taskName: widget.item.title,
                  providerName:
                      widget.item.selectedProviderInfo?.businessName ??
                          "Unknown",
                  providerLocation: widget.item.locationText,
                  providerDuration: widget.item.duration,
                  providerAmount: paymentAmount,
                  isLongTerm: widget.item.isLongTerm,
                  currency: widget.item.currency,
                  jobId: widget.item.id,
                );
              }
            },
          ),

        if (widget.item.paymentStatus == "succeeded" &&
            widget.item.invoiceUrl != null)
          PrimaryButton(
            width: isCompact ? double.infinity : 180,
            height: 44,
            label: "View Receipt",
            onPressed: () async {
              if (widget.item.invoiceUrl != null) {
                await launchUrl(Uri.parse(widget.item.invoiceUrl!));
              }
            },
            isOutlined: true,
            borderSide: const BorderSide(color: AppColors.cardBorder, width: 1),
            textColor: AppColors.textSecondary,
          ),

        if (widget.item.paymentStatus == "refunded")
          PrimaryButton(
            width: isCompact ? double.infinity : 210,
            height: 44,
            label: "View Refund Details",
            onPressed: () =>
                showRefundedServiceDetailsDialog(context, jobId: widget.item.id),
            isOutlined: true,
            borderSide: const BorderSide(color: AppColors.cardBorder, width: 1),
            textColor: AppColors.textSecondary,
          ),
      ],
    );
  }
}
