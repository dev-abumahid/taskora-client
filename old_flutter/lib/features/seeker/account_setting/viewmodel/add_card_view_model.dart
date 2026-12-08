import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/shared/constants/profile_status.dart';

import '../model/get_cards/get_cards_response_data.dart';
import 'add_card_state.dart';
import 'billing_repo.dart';
import 'card_repo.dart';
import 'profile_repo.dart';

final addCardProvider =
    AsyncNotifierProvider.autoDispose<AddCardViewModel, AddCardState>(
      () => AddCardViewModel(),
    );

class AddCardViewModel extends AsyncNotifier<AddCardState> {
  @override
  FutureOr<AddCardState> build() {
    return AddCardState();
  }

  Future<void> fetchProfileCompleteness() async {
    state = const AsyncLoading();

    final result = await AsyncValue.guard(
      () => ref.read(profileRepoProvider).fetchCompleteness(),
    );

    result.value?.fold(
      (l) {
        state = AsyncData(state.value!.copyWith(isProfileComplete: false));
      },
      (r) {
        final isComplete = r.data?.profile == ProfileStatus.completed;
        state = AsyncData(state.value!.copyWith(isProfileComplete: isComplete));
      },
    );
  }

  Future<void> createBillingCustomer() async {
    state = const AsyncLoading();

    final result = await AsyncValue.guard(
      () => ref.read(billingRepoProvider).createBillingCustomer(),
    );

    result.value?.fold(
      (l) {
        state = AsyncData(state.value!.copyWith(billingCustomerId: ''));
      },
      (r) {
        final id = r.data?.customerId ?? '';
        state = AsyncData(state.value!.copyWith(billingCustomerId: id));
      },
    );
  }

  Future<void> fetchCards() async {
    state = const AsyncLoading();

    final result = await AsyncValue.guard(
      () => ref.read(cardRepoProvider).fetchCards(),
    );

    result.value?.fold(
      (l) {
        state = AsyncData(state.value!.copyWith(errorMessage: l.message));
      },
      (r) {
        final cards = r.data ?? <GetCardsResponseData>[];
        state = AsyncData(state.value!.copyWith(cards: cards));
      },
    );
  }

  Future<void> deleteCard(String id) async {
    state = const AsyncLoading();

    final result = await AsyncValue.guard(
      () => ref.read(cardRepoProvider).delete(id),
    );

    result.value?.fold(
      (l) {
        state = AsyncData(state.value!.copyWith(errorMessage: l.message));
      },
      (r) {
        state = AsyncData(
          state.value!.copyWith(
            cards: state.value!.cards
                .where((card) => card.cardId != id)
                .toList(),
          ),
        );
      },
    );
  }
}
