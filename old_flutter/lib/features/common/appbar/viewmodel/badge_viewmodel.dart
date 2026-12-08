import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/features/common/appbar/viewmodel/badge_provider.dart';
import 'package:service_marketplace_au_frontend/features/common/appbar/viewmodel/badge_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final badgeViewModelProvider = Provider<BadgeViewModel>((ref) {
  return BadgeViewModel(ref, ref.read(badgeRepositoryProvider));
});

class BadgeViewModel {
  final Ref ref;
  final BadgeRepository repository;

  BadgeViewModel(this.ref, this.repository);

  Future<void> loadBadges() async {
    final notifRes = await repository.getNotificationUnreadCount();

    final user = await Supabase.instance.client.auth.getUser();
    if (user.user?.userMetadata?['role'] != 'admin') {
      final msgRes = await repository.getConversationUnreadCount();

      ref.read(badgeProvider.notifier)
        ..setNotificationCount(notifRes.data?.count ?? 0)
        ..setMessageCount(msgRes.data?.count ?? 0);
    } else {
      ref.read(badgeProvider.notifier)
        ..setNotificationCount(notifRes.data?.count ?? 0)
        ..setMessageCount(0);
    }
  }
}
