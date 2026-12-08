import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/functions.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/model/get_cancel_service_preview/get_cancel_service_preview_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/model/get_cancel_service_preview/get_cancel_service_preview_response_data.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/model/post_cancel_service/post_cancel_service_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/viewmodel/service_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

class CancelRequestedServiceScreen extends ConsumerStatefulWidget {
  final String serviceId;
  const CancelRequestedServiceScreen({super.key, required this.serviceId});

  @override
  ConsumerState<CancelRequestedServiceScreen> createState() =>
      _CancelRequestedServiceScreenState();
}

class _CancelRequestedServiceScreenState
    extends ConsumerState<CancelRequestedServiceScreen> {
  GetCancelServicePreviewResponseData? previewData;
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _loadPreview();
  }

  Future<void> _loadPreview() async {
    if (mounted) {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
    }
    try {
      final response = await ref
          .read(serviceDetailViewModelProvider.notifier)
          .getCancelServicePreview(
            request: GetCancelServicePreviewRequest(id: widget.serviceId),
          );

      if (!mounted) return;
      setState(() {
        previewData = response.data;
        isLoading = false;
      });
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() {
        errorMessage = _extractErrorMessage(
          e,
          fallback: 'Failed to load cancellation details.',
        );
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Cancel Requested Service',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18),
        ),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => context.pop(false),
        ),
      ),
      backgroundColor: AppColors.background,
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
          ? _ErrorState(message: errorMessage!, onRetry: _loadPreview)
          : Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimens.screenHPadding,
                      vertical: AppDimens.mdLg,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _WarningBox(
                          fee: previewData!.cancellationFee,
                          currency: previewData!.currency,
                        ),
                        const SizedBox(height: AppDimens.lg),
                        _PaymentSection(data: previewData!),
                        const SizedBox(height: AppDimens.md),
                        const _RefundNote(),
                      ],
                    ),
                  ),
                ),
                _BottomActionsBar(jobId: widget.serviceId),
              ],
            ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 44,
              color: AppColors.error,
            ),
            const SizedBox(height: AppDimens.md),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: AppDimens.fontMd,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppDimens.lg),
            PrimaryButton(label: 'Retry', width: 160, onPressed: onRetry),
          ],
        ),
      ),
    );
  }
}

class _WarningBox extends StatelessWidget {
  final double fee;
  final String currency;
  const _WarningBox({required this.fee, required this.currency});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimens.md),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.1),
        border: Border.all(
          width: 1,
          color: AppColors.accent.withValues(alpha: 0.6),
        ),
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(
              Icons.access_time_filled,
              color: AppColors.accent,
              size: 20,
            ),
          ),
          const SizedBox(width: AppDimens.smMd),
          Expanded(
            child: RichText(
              softWrap: true,
              text: TextSpan(
                style: const TextStyle(
                  fontSize: AppDimens.fontMd,
                  color: AppColors.textSecondary,
                  height: 1.45,
                ),
                children: [
                  const TextSpan(
                    text:
                        'Cancelling within 48 hours of the scheduled service time will incur a ',
                  ),
                  TextSpan(
                    text: '${currencyFormat(currency, fee)} administrative fee',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const TextSpan(text: '.'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentSection extends StatelessWidget {
  final GetCancelServicePreviewResponseData data;
  const _PaymentSection({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimens.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Payment Summary',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: AppDimens.fontXl,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppDimens.mdLg),
          _PaymentRow(
            'Total Paid',
            currencyFormat(data.currency, data.paidAmount),
          ),
          const SizedBox(height: AppDimens.smMd),
          _PaymentRow(
            'Administrative fee',
            currencyFormat(data.currency, data.cancellationFee),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppDimens.md),
            child: Divider(height: 1, thickness: 1, color: AppColors.cardBorder),
          ),
          _PaymentRow(
            'Refund Amount',
            currencyFormat(data.currency, data.refundedAmount),
            isPrimary: true,
          ),
        ],
      ),
    );
  }
}

class _PaymentRow extends StatelessWidget {
  final String title;
  final String value;
  final bool isPrimary;

  const _PaymentRow(this.title, this.value, {this.isPrimary = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              color: isPrimary ? AppColors.primary : AppColors.textSecondary,
              fontSize: isPrimary ? AppDimens.fontLg : AppDimens.fontMd,
              fontWeight: isPrimary ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(width: AppDimens.sm),
        Text(
          value,
          style: TextStyle(
            color: isPrimary ? AppColors.primary : AppColors.textPrimary,
            fontSize: isPrimary ? AppDimens.fontLg : AppDimens.fontMd,
            fontWeight: isPrimary ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _RefundNote extends StatelessWidget {
  const _RefundNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.md,
        vertical: AppDimens.smMd,
      ),
      decoration: BoxDecoration(
        color: AppColors.primaryLight.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 1.5),
            child: Icon(
              Icons.info_outline_rounded,
              size: 17,
              color: AppColors.primary,
            ),
          ),
          SizedBox(width: AppDimens.sm),
          Expanded(
            child: Text(
              'The refund will be processed to your original payment method.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppDimens.fontSmMd,
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomActionsBar extends StatelessWidget {
  final String jobId;
  const _BottomActionsBar({required this.jobId});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.cardBorder)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppDimens.screenHPadding,
            AppDimens.md,
            AppDimens.screenHPadding,
            AppDimens.mdLg,
          ),
          child: _Actions(jobId: jobId),
        ),
      ),
    );
  }
}

class _Actions extends ConsumerStatefulWidget {
  final String jobId;
  const _Actions({required this.jobId});

  @override
  ConsumerState<_Actions> createState() => _ActionsState();
}

class _ActionsState extends ConsumerState<_Actions> {
  bool _isSubmitting = false;

  Future<void> _onConfirm() async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);
    try {
      await ref
          .read(serviceDetailViewModelProvider.notifier)
          .cancelService(request: PostCancelServiceRequest(id: widget.jobId));
      if (!mounted) return;
      Navigator.pop(context, true);
    } on DioException catch (e) {
      if (!mounted) return;
      final message = _extractErrorMessage(
        e,
        fallback: 'Something went wrong. Please try again.',
      );
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = LayoutUtils.isMobile(context);

    final goBackButton = PrimaryButton(
      label: 'Go Back',
      onPressed: _isSubmitting ? null : () => Navigator.pop(context, false),
      isOutlined: true,
      textColor: AppColors.textSecondary,
      borderSide: const BorderSide(color: AppColors.cardBorder, width: 1.2),
    );

    final confirmButton = PrimaryButton(
      label: 'Confirm Cancellation',
      color: AppColors.error,
      isLoading: _isSubmitting,
      onPressed: _isSubmitting ? null : _onConfirm,
    );

    return Flex(
      direction: isMobile ? Axis.vertical : Axis.horizontal,
      spacing: AppDimens.smMd,
      crossAxisAlignment: isMobile
          ? CrossAxisAlignment.stretch
          : CrossAxisAlignment.center,
      children: [
        isMobile ? goBackButton : Expanded(child: goBackButton),
        isMobile ? confirmButton : Expanded(child: confirmButton),
      ],
    );
  }
}

String _extractErrorMessage(DioException error, {required String fallback}) {
  final data = error.response?.data;
  if (data is Map) {
    final rawMsg = data['message'];
    if (rawMsg is List) {
      final parts = rawMsg
          .map((e) => e?.toString().trim() ?? '')
          .where((s) => s.isNotEmpty)
          .toList();
      if (parts.isNotEmpty) return parts.join(', ');
    } else if (rawMsg != null && rawMsg.toString().trim().isNotEmpty) {
      return rawMsg.toString().trim();
    }
    final err = data['error']?.toString().trim();
    if (err != null && err.isNotEmpty) return err;
  }
  return error.message?.trim().isNotEmpty == true
      ? error.message!.trim()
      : fallback;
}
