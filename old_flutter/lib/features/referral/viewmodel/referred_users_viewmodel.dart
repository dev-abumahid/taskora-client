import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/features/referral/data/referral_repository.dart';
import 'package:service_marketplace_au_frontend/features/referral/model/referred_users_response.dart';

/// Fetches recent preview items (limit 5) for a specific program ('provider' or 'seeker').
final recentReferredUsersProvider =
    FutureProvider.autoDispose.family<List<ReferredUserItem>, String?>((ref, program) async {
  final repo = ref.watch(referralRepositoryProvider);
  final res = await repo.fetchReferredUsers(
    page: 1,
    limit: 5,
    program: program,
  );
  return res.data.items;
});
