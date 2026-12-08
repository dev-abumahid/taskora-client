import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';

class ProviderWithdrawalItem {
  final String id;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String providerUserId;
  final num amount;
  final String currency;
  final String status;
  final String? stripeTransferId;
  final String? failureReason;
  final String? idempotencyKey;

  const ProviderWithdrawalItem({
    required this.id,
    this.createdAt,
    this.updatedAt,
    this.providerUserId = '',
    this.amount = 0,
    this.currency = 'AUD',
    this.status = 'pending',
    this.stripeTransferId,
    this.failureReason,
    this.idempotencyKey,
  });

  factory ProviderWithdrawalItem.fromJson(Map<String, dynamic> json) {
    return ProviderWithdrawalItem(
      id: (json['id'] as String?) ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'].toString())
          : null,
      providerUserId: (json['providerUserId'] as String?) ?? '',
      amount: (json['amount'] as num?) ?? 0,
      currency: (json['currency'] as String?) ?? 'AUD',
      status: (json['status'] as String?) ?? 'pending',
      stripeTransferId: json['stripeTransferId'] as String?,
      failureReason: json['failureReason'] as String?,
      idempotencyKey: json['idempotencyKey'] as String?,
    );
  }

  String get formattedDate {
    if (createdAt == null) return 'N/A';
    try {
      return DateFormat('dd MMM yyyy, hh:mm a').format(createdAt!.toLocal());
    } catch (_) {
      return createdAt.toString();
    }
  }

  String get formattedAmount {
    return '\$${amount.toStringAsFixed(2)} $currency';
  }

  String get userFriendlyStatus {
    switch (status.toLowerCase()) {
      case 'paid':
      case 'completed':
      case 'succeeded':
        return 'Paid';
      case 'pending':
      case 'processing':
        return 'Pending';
      case 'failed':
      case 'rejected':
        return 'Failed';
      default:
        return status.isNotEmpty
            ? '${status[0].toUpperCase()}${status.substring(1)}'
            : 'Unknown';
    }
  }

  Color get statusColor {
    switch (status.toLowerCase()) {
      case 'paid':
      case 'completed':
      case 'succeeded':
        return const Color(0xFF16A34A);
      case 'pending':
      case 'processing':
        return const Color(0xFFD97706);
      case 'failed':
      case 'rejected':
        return const Color(0xFFDC2626);
      default:
        return AppColors.textSecondary;
    }
  }

  Color get statusBgColor {
    switch (status.toLowerCase()) {
      case 'paid':
      case 'completed':
      case 'succeeded':
        return const Color(0xFFDCFCE7);
      case 'pending':
      case 'processing':
        return const Color(0xFFFEF3C7);
      case 'failed':
      case 'rejected':
        return const Color(0xFFFEE2E2);
      default:
        return const Color(0xFFF3F4F6);
    }
  }
}

class ProviderWithdrawalsData {
  final List<ProviderWithdrawalItem> items;
  final int total;
  final int page;
  final int limit;

  const ProviderWithdrawalsData({
    this.items = const [],
    this.total = 0,
    this.page = 1,
    this.limit = 10,
  });

  int get totalPages {
    final l = limit > 0 ? limit : 10;
    final pages = (total / l).ceil();
    return pages <= 0 ? 1 : pages;
  }

  factory ProviderWithdrawalsData.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const ProviderWithdrawalsData();

    // The backend returns the list under 'data' or 'items'
    final rawList = (json['data'] as List?) ?? (json['items'] as List?) ?? [];
    final parsedItems = rawList
        .whereType<Map<String, dynamic>>()
        .map(ProviderWithdrawalItem.fromJson)
        .toList();

    return ProviderWithdrawalsData(
      items: parsedItems,
      total: (json['total'] as num?)?.toInt() ?? parsedItems.length,
      page: (json['page'] as num?)?.toInt() ?? 1,
      limit: (json['limit'] as num?)?.toInt() ?? 20,
    );
  }
}

class ProviderWithdrawalsResponse {
  final bool success;
  final int statusCode;
  final String message;
  final ProviderWithdrawalsData data;

  const ProviderWithdrawalsResponse({
    this.success = false,
    this.statusCode = 200,
    this.message = '',
    this.data = const ProviderWithdrawalsData(),
  });

  factory ProviderWithdrawalsResponse.fromJson(Map<String, dynamic> json) {
    return ProviderWithdrawalsResponse(
      success: json['success'] == true,
      statusCode: (json['statusCode'] as num?)?.toInt() ?? 200,
      message: (json['message'] as String?) ?? '',
      data: ProviderWithdrawalsData.fromJson(
        json['data'] as Map<String, dynamic>?,
      ),
    );
  }
}
