import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/features/support/model/post_support_ticket/post_support_ticket_request.dart';
import 'package:service_marketplace_au_frontend/features/support/model/post_support_ticket/post_support_ticket_response.dart';
import 'package:service_marketplace_au_frontend/features/support/viewmodel/support_ticket_repository.dart';

/// ViewModel for submitting a support ticket.
final supportTicketViewModelProvider =
    AsyncNotifierProvider.autoDispose<SupportTicketViewModel, void>(
      SupportTicketViewModel.new,
    );

class SupportTicketViewModel extends AsyncNotifier<void> {
  /// Initialise synchronously so the initial state is [AsyncData],
  /// not [AsyncLoading], which would otherwise fire listeners prematurely.
  @override
  void build() {
    return;
  }

  /// Submit a new support ticket.
  /// Returns the created ticket response on success, or null on failure.
  Future<PostSupportTicketResponse?> submitTicket({
    required PostSupportTicketRequest request,
  }) async {
    state = const AsyncLoading();

    final result = await AsyncValue.guard<PostSupportTicketResponse>(
      () => ref
          .read(supportTicketRepositoryProvider)
          .submitTicket(request: request),
    );

    if (result.hasError) {
      state = AsyncError(result.error!, result.stackTrace!);
      return null;
    }

    state = const AsyncData(null);
    return result.value;
  }
}
