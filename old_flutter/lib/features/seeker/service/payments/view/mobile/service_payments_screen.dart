import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../app/theme/app_colors.dart';
import '../../../../../../../routing/route_names.dart';
import '../../../../../../shared/constants/payment_filter.dart';
import '../../../../../../shared/widgets/no_data_widget.dart';
import '../../../../../payment/model/get_payment_services/get_payment_services_request.dart';
import '../../../../../payment/model/get_payment_services/get_payment_services_response_data.dart';
import '../../../../../payment/view/web/dialog/basic_contract_form_dialog.dart';
import '../../../../bids/view/mobile/models/payment_data.dart';
import '../../../../bids/view/mobile/widgets/payment_summary.dart';
import '../../../../bids/viewmodel/accept_offer_viewmodel.dart';
import '../../../services/view/mobile/widgets/custom_tab_item.dart';
import '../../view_model/payment_state.dart';
import '../../view_model/payment_view_model.dart';
import 'widgets/service_payment_card.dart';

class ServicePaymentsScreen extends ConsumerStatefulWidget {
  const ServicePaymentsScreen({super.key});

  @override
  ConsumerState<ServicePaymentsScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends ConsumerState<ServicePaymentsScreen> {
  final _scrollCtrl = ScrollController();
  String? _loadingJobId;

  @override
  void initState() {
    super.initState();

    _scrollCtrl.addListener(_onScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final viewModel = ref.read(paymentProvider.notifier);

      viewModel.resetPagination();
      _fetchPayments(PaymentFilter.all);
    });
  }

  @override
  Widget build(BuildContext context) {
    final watch = ref.watch(paymentProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Payments'),
        leading: InkWell(
          child: const Icon(Icons.arrow_back_ios_new_rounded),
          onTap: () => context.pop(),
        ),
      ),
      backgroundColor: AppColors.background,

      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTabBar(watch.value ?? PaymentState()),

            Expanded(
              child: watch.when(
                data: (PaymentState state) {
                  if (state.items.isEmpty) return const NoDataWidget();

                  return Column(
                    children: [
                      Expanded(
                        child: ListView.separated(
                          controller: _scrollCtrl,
                          itemBuilder: (context, index) {
                            final service = state.items[index];

                            return ServicePaymentCard(
                              item: service,
                              isPayLoading: _loadingJobId == service.id,
                              onTap: () {
                                context.push(
                                  '${RouteNames.seekerPayment}/service/${service.id}',
                                  extra: service.id,
                                );
                              },

                              onPay: () => _onPay(service),
                            );
                          },
                          separatorBuilder: (context, index) {
                            return const SizedBox(height: 20);
                          },
                          itemCount: state.items.length,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                      ),

                      if (state.isLoading)
                        const Padding(
                          padding: EdgeInsets.all(12),
                          child: CircularProgressIndicator(),
                        ),
                    ],
                  );
                },
                error: (Object error, StackTrace stackTrace) {
                  return const NoDataWidget();
                },
                loading: () => const Center(child: CircularProgressIndicator()),
              ),
            ),
          ],
        ),
      ),
    );
  }

  SingleChildScrollView _buildTabBar(PaymentState state) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        spacing: 10,
        children: [
          CustomTabItem(
            text: 'All',
            isSelected: state.filter == PaymentFilter.all,
            onTap: () => _onChangeTab(PaymentFilter.all),
          ),
          CustomTabItem(
            text: 'Due',
            isSelected: state.filter == PaymentFilter.due,
            onTap: () => _onChangeTab(PaymentFilter.due),
          ),
          CustomTabItem(
            text: 'Paid',
            isSelected: state.filter == PaymentFilter.paid,
            onTap: () => _onChangeTab(PaymentFilter.paid),
          ),
          CustomTabItem(
            text: 'Refunded',
            isSelected: state.filter == PaymentFilter.refunded,
            onTap: () => _onChangeTab(PaymentFilter.refunded),
          ),
        ],
      ),
    );
  }

  void _onChangeTab(String filter) {
    final viewModel = ref.read(paymentProvider.notifier);

    viewModel.resetPagination();
    viewModel.setFilter(filter);

    _fetchPayments(filter);
  }

  void _onPay(ServicePaymentInfoItem item) async {
    if (_loadingJobId != null) return;

    double paymentAmount = item.acceptedOfferPrice?.toDouble() ?? 0;
    bool canProceedToPayment = true;

    if (item.isLongTerm) {
      if (!item.hasContract) {
        final double? contractDeposit = await showBasicContractOfferDialog(
          context,
          isLongTerm: item.isLongTerm,
          jobId: item.id,
          taskTitle: item.title,
          taskLocation: item.locationText,
          taskDuration: item.duration,
          taskCategory: item.category['name'] ?? "General",
          taskOffer: item.acceptedOfferPrice?.toDouble() ?? 0,
          currency: item.currency,
        );

        if (contractDeposit != null && contractDeposit > 0) {
          paymentAmount = contractDeposit;
          canProceedToPayment = true;
        } else {
          canProceedToPayment = false;
        }
      } else if (item.contractDeposit != null && item.contractDeposit! > 0) {
        // Contract deposit already fetched simultaneously with my-request-payments
        paymentAmount = item.contractDeposit!;
        canProceedToPayment = true;
      } else {
        // Fallback: not in model, fetch via GET /api/jobs/{id}/contract with in-button loading
        setState(() {
          _loadingJobId = item.id;
        });
        try {
          final contractRes = await ref
              .read(acceptOfferViewModelProvider.notifier)
              .getJobContract(jobId: item.id);

          if (contractRes.success &&
              contractRes.data != null &&
              contractRes.data!.depositAmount > 0) {
            paymentAmount = contractRes.data!.depositAmount;
          }
        } catch (e) {
          debugPrint("Failed to fetch contract: $e");
        } finally {
          if (mounted) {
            setState(() {
              _loadingJobId = null;
            });
          }
        }
      }
    }

    if (canProceedToPayment && mounted) {
      final summary = PaymentData(
        serviceId: item.id,
        routeName: RouteNames.seekerPayment,
        title: item.title,
        providerName: item.selectedProviderInfo?.businessName ?? '',
        location: item.locationText,
        duration: item.duration,
        currency: item.currency,
        acceptedPrice: paymentAmount,
        isLongTerm: item.isLongTerm,
      );

      bool? isPaymentSuccess = await showPaymentSummaryBottomSheet(
        context,
        summary: summary,
      );

      if (isPaymentSuccess == true) {
        final viewModel = ref.read(paymentProvider.notifier);
        viewModel.resetPagination();

        final filter = ref.read(paymentProvider).value?.filter;
        if (filter != null) {
          await _fetchPayments(filter);
        }
      }
    }
  }

  Future<void> _fetchPayments(String filter) async {
    final notifier = ref.read(paymentProvider.notifier);

    final request = GetPaymentServicesRequest(
      paymentStatus: filter,
      page: notifier.page,
      limit: notifier.limit,
    );

    await notifier.fetchPaymentServices(request);
  }

  void _onScroll() {
    if (!_scrollCtrl.hasClients) return;

    final position = _scrollCtrl.position;

    if (position.pixels >= position.maxScrollExtent - 200) {
      _loadMore();
    }
  }

  Future<void> _loadMore() async {
    final notifier = ref.read(paymentProvider.notifier);

    final state = ref.read(paymentProvider).value;

    if (state == null) return;

    if (state.isLoading) return;

    if (notifier.total <= state.items.length) return;

    final request = GetPaymentServicesRequest(
      paymentStatus: state.filter,
      page: notifier.page,
      limit: notifier.limit,
    );

    await notifier.fetchPaymentServicesMore(request);
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }
}
