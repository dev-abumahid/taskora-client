import '../../../posted_tasks/model/get_requested_services/get_requested_services_response_data.dart';

class ActiveBiddingState {
  final List<ServiceItem> data;
  final bool isLoading;
  final String? errorMessage;

  const ActiveBiddingState({
    this.data = const <ServiceItem>[],
    this.isLoading = false,
    this.errorMessage,
  });

  ActiveBiddingState copyWith({
    List<ServiceItem>? data,
    bool? isLoading,
    String? errorMessage,
  }) {
    return ActiveBiddingState(
      data: data ?? this.data,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}
