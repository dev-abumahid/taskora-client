import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/model/get_contract_pdf/get_contract_pdf_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/model/get_contract_pdf/get_contract_pdf_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/model/get_job_contract/get_job_contract_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/model/post_accept_jobs_cotract.dart/post_accept_jobs_cotract_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/model/post_accept_jobs_cotract.dart/post_accept_jobs_cotract_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/model/post_payment_checkout/post_payment_checkout_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/model/post_payment_checkout/post_payment_checkout_response.dart';

final acceptOfferRepositoryProvider = Provider<AcceptOfferRepository>(
  (ref) => AcceptOfferRepository(),
);

class AcceptOfferRepository {
  final Map<String, JobContractData> _contractCache = {};

  Future<GetJobContractResponse> getJobContract({
    required String jobId,
    bool useCache = true,
  }) async {
    if (useCache && _contractCache.containsKey(jobId)) {
      return GetJobContractResponse(
        success: true,
        statusCode: 200,
        message: 'Contract fetched from cache',
        data: _contractCache[jobId],
      );
    }
    try {
      final response = await ApiClient.instance.get(
        AppEndpoints.acceptJobContract.replaceAll('{id}', jobId),
      );

      final result = GetJobContractResponse.fromJson(response.data);
      if (result.success && result.data != null) {
        _contractCache[jobId] = result.data!;
      }
      return result;
    } catch (e) {
      debugPrint('Repository Error (getJobContract): $e');
      rethrow;
    }
  }

  Future<PostAcceptJobsContractResponse> sendContractInfo({
    required PostAcceptJobsContractRequest request,
  }) async {
    try {
      final response = await ApiClient.instance.post(
        AppEndpoints.acceptJobContract.replaceAll('{id}', request.id),
        data: request.toBodyJson(),
      );

      debugPrint('Send Contract Info Success: ${response.data}');

      return PostAcceptJobsContractResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (sendContractInfo): $e');
      rethrow;
    }
  }

  Future<PostPaymentCheckoutResponse> getStripePaymentCheckout({
    required PostPaymentCheckoutRequest request,
  }) async {
    try {
      final response = await ApiClient.instance.post(
        AppEndpoints.providerContractPayment.replaceAll('{jobId}', request.id),
        data: request.toJson(),
      );

      debugPrint('Stripe Checkout Success: ${response.data}');

      return PostPaymentCheckoutResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (getStripePaymentCheckout): $e');
      rethrow;
    }
  }

  Future<Uint8List> getContractPDFDownload({
    required GetContractPdfRequest request,
  }) async {
    try {
      final response = await ApiClient.instance.get(
        '/jobs/${request.jobID}/contract/pdf',
      );

      final pdfResponse = GetContractPdfResponse.fromJson(
        response.data as Map<String, dynamic>,
      );

      final bytes = base64Decode(pdfResponse.data.pdfBase64);

      debugPrint('PDF Download Success (${bytes.length} bytes)');

      return bytes;
    } catch (e) {
      debugPrint('Repository Error (getContractPDFDownload): $e');
      rethrow;
    }
  }
}
