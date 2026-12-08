import '../model/get_cards/get_cards_response_data.dart';

class AddCardState {
  final List<GetCardsResponseData> cards;
  final bool isProfileComplete;
  final String billingCustomerId;
  final String? errorMessage;

  const AddCardState({
    this.cards = const <GetCardsResponseData>[],
    this.billingCustomerId = '',
    this.isProfileComplete = false,
    this.errorMessage,
  });

  AddCardState copyWith({
    List<GetCardsResponseData>? cards,
    bool? isProfileComplete,
    String? billingCustomerId,
    String? errorMessage,
  }) {
    return AddCardState(
      cards: cards ?? this.cards,
      isProfileComplete: isProfileComplete ?? this.isProfileComplete,
      billingCustomerId: billingCustomerId ?? this.billingCustomerId,
      errorMessage: errorMessage,
    );
  }
}
