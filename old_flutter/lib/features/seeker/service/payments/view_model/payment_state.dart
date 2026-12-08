import '../../../../../shared/constants/payment_filter.dart';
import '../../../../payment/model/get_payment_services/get_payment_services_response_data.dart';

class PaymentState {
  final bool isLoading;
  final List<ServicePaymentInfoItem> items;
  final String filter;
  final String? errorMessage;

  const PaymentState({
    this.isLoading = false,
    this.items = const <ServicePaymentInfoItem>[],
    this.filter = PaymentFilter.all,
    this.errorMessage,
  });

  PaymentState copyWith({
    bool? isLoading,
    List<ServicePaymentInfoItem>? items,
    String? filter,
    String? errorMessage,
  }) {
    return PaymentState(
      isLoading: isLoading ?? this.isLoading,
      items: items ?? this.items,
      filter: filter ?? this.filter,
      errorMessage: errorMessage,
    );
  }
}
