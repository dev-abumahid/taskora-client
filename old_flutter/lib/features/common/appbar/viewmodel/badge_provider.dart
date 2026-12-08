import 'package:flutter_riverpod/flutter_riverpod.dart';

class BadgeState {
  final int notificationCount;
  final int messageCount;

  const BadgeState({this.notificationCount = 0, this.messageCount = 0});

  BadgeState copyWith({int? notificationCount, int? messageCount}) {
    return BadgeState(
      notificationCount: notificationCount ?? this.notificationCount,
      messageCount: messageCount ?? this.messageCount,
    );
  }
}

final badgeProvider = NotifierProvider<BadgeNotifier, BadgeState>(
  BadgeNotifier.new,
);

class BadgeNotifier extends Notifier<BadgeState> {
  @override
  BadgeState build() => const BadgeState();

  void setNotificationCount(int count) {
    state = state.copyWith(notificationCount: count);
  }

  void setMessageCount(int count) {
    state = state.copyWith(messageCount: count);
  }
}
