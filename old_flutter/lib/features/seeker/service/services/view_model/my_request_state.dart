import '../../../posted_tasks/model/get_requested_services/get_requested_services_response_data.dart';

class MyRequestState {
  final bool isLoading;
  final List<ServiceItem> data;
  final String filter;
  final String? errorMessage;

  const MyRequestState({
    this.isLoading = false,
    this.data = const <ServiceItem>[],
    this.filter = 'requested',
    this.errorMessage,
  });

  MyRequestState copyWith({
    bool? isLoading,
    List<ServiceItem>? data,
    String? filter,
    String? errorMessage,
  }) {
    return MyRequestState(
      isLoading: isLoading ?? this.isLoading,
      data: data ?? this.data,
      filter: filter ?? this.filter,
      errorMessage: errorMessage,
    );
  }
}
