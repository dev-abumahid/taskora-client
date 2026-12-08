import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/features/provider/payment/model/provider_payment_item.dart';

class ProviderPaymentListResponse {
  final List<ProviderPaymentItem> data;
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  const ProviderPaymentListResponse({
    required this.data,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory ProviderPaymentListResponse.fromJson(Map<String, dynamic> json) {
    final raw = json['items'] as List<dynamic>? ?? [];
    return ProviderPaymentListResponse(
      data: raw
          .map((e) => ProviderPaymentItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      total: (json['total'] as num?)?.toInt() ?? 0,
      page: (json['page'] as num?)?.toInt() ?? 1,
      limit: (json['limit'] as num?)?.toInt() ?? AppConstants.defaultLimitSize,
      totalPages: (json['totalPages'] as num?)?.toInt() ?? 1,
    );
  }
}
