import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/features/referral/data/referral_repository.dart';
import 'package:service_marketplace_au_frontend/features/referral/model/wallet_transactions_models.dart';

class WalletTransactionsQuery {
  final int page;
  final int limit;
  final String? walletType;
  final String? transactionType;
  final String? from;
  final String? to;

  const WalletTransactionsQuery({
    this.page = 1,
    this.limit = 20,
    this.walletType,
    this.transactionType,
    this.from,
    this.to,
  });

  WalletTransactionsQuery copyWith({
    int? page,
    int? limit,
    String? walletType,
    String? transactionType,
    String? from,
    String? to,
  }) {
    return WalletTransactionsQuery(
      page: page ?? this.page,
      limit: limit ?? this.limit,
      walletType: walletType ?? this.walletType,
      transactionType: transactionType ?? this.transactionType,
      from: from ?? this.from,
      to: to ?? this.to,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WalletTransactionsQuery &&
          runtimeType == other.runtimeType &&
          page == other.page &&
          limit == other.limit &&
          walletType == other.walletType &&
          transactionType == other.transactionType &&
          from == other.from &&
          to == other.to;

  @override
  int get hashCode => Object.hash(
        page,
        limit,
        walletType,
        transactionType,
        from,
        to,
      );
}

final walletTransactionsProvider = FutureProvider.autoDispose
    .family<WalletTransactionsResponse, WalletTransactionsQuery>(
  (ref, query) async {
    final repo = ref.watch(referralRepositoryProvider);
    return repo.fetchWalletTransactions(
      page: query.page,
      limit: query.limit,
      walletType: query.walletType,
      transactionType: query.transactionType,
      from: query.from,
      to: query.to,
    );
  },
);
