import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/model/get_job_contract/get_job_contract_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/posted_tasks/model/get_requested_services/get_requested_services_response_data.dart';

class GetPaymentServicesResponseData {
  final List<ServicePaymentInfoItem> items;
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  const GetPaymentServicesResponseData({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory GetPaymentServicesResponseData.fromJson(Map<String, dynamic> json) {
    return GetPaymentServicesResponseData(
      items:
          (json['items'] as List<dynamic>?)
              ?.map(
                (e) =>
                    ServicePaymentInfoItem.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          [],
      total: json['total'] as int? ?? 0,
      page: json['page'] as int? ?? 1,
      limit: json['limit'] as int? ?? AppConstants.defaultLimitSize,
      totalPages: json['totalPages'] as int? ?? 0,
    );
  }
}

class ServicePaymentInfoItem {
  final String id;
  final String jobRef;
  final String title;
  final String description;
  final String locationText;

  final num budgetPrice;
  final num? acceptedOfferPrice;
  final num? topBidPrice;

  final String currency;
  final String status;
  final String? paymentStatus;
  final String? invoiceUrl;
  final Map<String, dynamic> category;
  final SelectedProviderInfo? selectedProviderInfo;
  final String duration;
  final String createdAt;
  final bool isLongTerm;
  final int bidCount;
  final bool hasContract;
  final double? contractDeposit;
  final JobContractData? contractData;

  const ServicePaymentInfoItem({
    required this.id,
    required this.jobRef,
    required this.title,
    required this.description,
    required this.locationText,
    required this.budgetPrice,
    required this.acceptedOfferPrice,
    required this.currency,
    required this.status,
    required this.isLongTerm,
    required this.paymentStatus,
    this.invoiceUrl,
    required this.category,
    required this.selectedProviderInfo,
    required this.duration,
    required this.createdAt,
    required this.bidCount,
    required this.topBidPrice,
    required this.hasContract,
    this.contractDeposit,
    this.contractData,
  });

  ServicePaymentInfoItem copyWith({
    String? id,
    String? jobRef,
    String? title,
    String? description,
    String? locationText,
    num? budgetPrice,
    num? acceptedOfferPrice,
    num? topBidPrice,
    String? currency,
    String? status,
    String? paymentStatus,
    String? invoiceUrl,
    Map<String, dynamic>? category,
    SelectedProviderInfo? selectedProviderInfo,
    String? duration,
    String? createdAt,
    bool? isLongTerm,
    int? bidCount,
    bool? hasContract,
    double? contractDeposit,
    JobContractData? contractData,
  }) {
    return ServicePaymentInfoItem(
      id: id ?? this.id,
      jobRef: jobRef ?? this.jobRef,
      title: title ?? this.title,
      description: description ?? this.description,
      locationText: locationText ?? this.locationText,
      budgetPrice: budgetPrice ?? this.budgetPrice,
      acceptedOfferPrice: acceptedOfferPrice ?? this.acceptedOfferPrice,
      topBidPrice: topBidPrice ?? this.topBidPrice,
      currency: currency ?? this.currency,
      status: status ?? this.status,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      invoiceUrl: invoiceUrl ?? this.invoiceUrl,
      category: category ?? this.category,
      selectedProviderInfo: selectedProviderInfo ?? this.selectedProviderInfo,
      duration: duration ?? this.duration,
      createdAt: createdAt ?? this.createdAt,
      isLongTerm: isLongTerm ?? this.isLongTerm,
      bidCount: bidCount ?? this.bidCount,
      hasContract: hasContract ?? this.hasContract,
      contractDeposit: contractDeposit ?? this.contractDeposit,
      contractData: contractData ?? this.contractData,
    );
  }

  factory ServicePaymentInfoItem.fromJson(Map<String, dynamic> json) {
    return ServicePaymentInfoItem(
      id: json['id'] as String? ?? '',
      jobRef: json['jobRef'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      locationText: json['locationText'] as String? ?? '',

      budgetPrice: json['budgetPrice'] as num? ?? 0,
      acceptedOfferPrice: json['acceptedOfferPrice'] as num? ?? 0,
      topBidPrice: json['topBidPrice'] as num?,

      currency: json['currency'] as String? ?? '',
      status: json['status'] as String? ?? 'posted',
      paymentStatus: json['paymentStatus'] as String?,
      duration: json['duration'] as String? ?? '',
      invoiceUrl: json['invoiceUrl'] as String?,
      category: json['category'] as Map<String, dynamic>? ?? {},
      selectedProviderInfo: json['selectedProviderInfo'] != null
          ? SelectedProviderInfo.fromJson(
              json['selectedProviderInfo'] as Map<String, dynamic>,
            )
          : null,
      isLongTerm: json['isLongTerm'] as bool? ?? false,
      createdAt: json['createdAt'] as String? ?? '',
      bidCount: json['bidCount'] as int? ?? 0,
      hasContract: json['hasContract'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'jobRef': jobRef,
      'title': title,
      'description': description,
      'locationText': locationText,
      'budgetPrice': budgetPrice,
      'status': status,
      'paymentStatus': paymentStatus,
      'invoiceUrl': invoiceUrl,
      'category': category,
      'selectedProviderInfo': selectedProviderInfo,
      'duration': duration,
      'isLongTerm': isLongTerm,
      'createdAt': createdAt,
      'bidCount': bidCount,
      'topBidPrice': topBidPrice,
    };
  }
}
