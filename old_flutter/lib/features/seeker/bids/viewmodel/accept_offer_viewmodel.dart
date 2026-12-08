import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/model/get_contract_pdf/get_contract_pdf_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/model/get_job_contract/get_job_contract_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/model/post_accept_jobs_cotract.dart/post_accept_jobs_cotract_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/model/post_accept_jobs_cotract.dart/post_accept_jobs_cotract_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/model/post_payment_checkout/post_payment_checkout_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/model/post_payment_checkout/post_payment_checkout_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/viewmodel/accept_offer_repository.dart';

final acceptOfferViewModelProvider =
    AsyncNotifierProvider<
      AcceptOfferViewModel,
      PostAcceptJobsContractResponse?
    >(AcceptOfferViewModel.new);

class AcceptOfferViewModel
    extends AsyncNotifier<PostAcceptJobsContractResponse?> {
  @override
  Future<PostAcceptJobsContractResponse?> build() async {
    return null;
  }

  Future<void> acceptOfferContract({
    required PostAcceptJobsContractRequest request,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(acceptOfferRepositoryProvider);
      return await repo.sendContractInfo(request: request);
    });

    // Rethrow if an error was captured so the calling try-catch can intercept it
    if (state.hasError) {
      throw state.error!;
    }
  }

  Future<PostPaymentCheckoutResponse> getStripePaymentCheckout({
    required PostPaymentCheckoutRequest request,
  }) async {
    final repo = ref.read(acceptOfferRepositoryProvider);
    final response = await repo.getStripePaymentCheckout(request: request);
    return response;
  }

  Future<GetJobContractResponse> getJobContract({
    required String jobId,
    bool useCache = true,
  }) async {
    final repo = ref.read(acceptOfferRepositoryProvider);
    return await repo.getJobContract(jobId: jobId, useCache: useCache);
  }

  Future<Uint8List> getContractPDFDownload({
    required GetContractPdfRequest request,
  }) async {
    final repo = ref.read(acceptOfferRepositoryProvider);
    final response = await repo.getContractPDFDownload(request: request);
    return response;
  }
}
