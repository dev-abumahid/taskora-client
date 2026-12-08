import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/chat/viewmodel/chat_repository.dart';
import 'package:service_marketplace_au_frontend/features/provider/booking/model/booking_detail.dart';
import 'package:service_marketplace_au_frontend/features/provider/booking/viewmodel/booking_viewmodel.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/app_bars/secondary_app_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/details_photos_gallery.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/photo_gallery.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

class ProviderBookingDetailsPage extends ConsumerStatefulWidget {
  final String bookingId;

  const ProviderBookingDetailsPage({super.key, required this.bookingId});

  @override
  ConsumerState<ProviderBookingDetailsPage> createState() =>
      _ProviderBookingDetailsPageState();
}

class _ProviderBookingDetailsPageState
    extends ConsumerState<ProviderBookingDetailsPage> {
  // Notifiers for managing state without setState
  final _detail = ValueNotifier<BookingDetail?>(null);
  final _pageLoading = ValueNotifier<bool>(true);
  final _approveLoading = ValueNotifier<bool>(false);
  final _rejectLoading = ValueNotifier<bool>(false);
  final _error = ValueNotifier<String?>(null);

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _detail.dispose();
    _pageLoading.dispose();
    _approveLoading.dispose();
    _rejectLoading.dispose();
    _error.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    _pageLoading.value = true;
    _error.value = null;
    try {
      final detail = await ref
          .read(bookingViewModelProvider.notifier)
          .getBookingDetail(widget.bookingId);
      _detail.value = detail;
    } catch (e) {
      _error.value = e.toString();
    } finally {
      _pageLoading.value = false;
    }
  }

  Future<void> _approve() async {
    _approveLoading.value = true;
    try {
      final ok = await ref
          .read(bookingViewModelProvider.notifier)
          .approveBooking(widget.bookingId);
      if (ok) {
        ref.invalidate(bookingsByStatusProvider);
        if (mounted) Navigator.of(context).pop();
      } else {
        _showSnack('Failed to approve booking. Please try again.');
      }
    } finally {
      _approveLoading.value = false;
    }
  }

  Future<void> _reject() async {
    _rejectLoading.value = true;
    try {
      final ok = await ref
          .read(bookingViewModelProvider.notifier)
          .rejectBooking(widget.bookingId);
      if (ok) {
        ref.invalidate(bookingsByStatusProvider);
        if (mounted) Navigator.of(context).pop();
      } else {
        _showSnack('Failed to reject booking. Please try again.');
      }
    } finally {
      _rejectLoading.value = false;
    }
  }

  void _showSnack(String msg) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SecondaryAppBar(title: "Bookings Details"),
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([
            _pageLoading,
            _error,
            _detail,
            _approveLoading,
            _rejectLoading,
          ]),
          builder: (context, _) {
            if (_pageLoading.value) {
              return const Center(child: CircularProgressIndicator());
            }

            final detail = _detail.value;
            final error = _error.value;

            if (error != null || detail == null) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: AppColors.error,
                      size: 48,
                    ),
                    const SizedBox(height: AppDimens.md),
                    const Text(
                      "Could not load booking details",
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: AppDimens.md),
                    PrimaryButton(
                      label: "Retry",
                      onPressed: _load,
                      width: 120,
                      height: 40,
                    ),
                  ],
                ),
              );
            }

            final isAnyActionLoading =
                _approveLoading.value || _rejectLoading.value;

            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimens.screenHPadding,
                      vertical: AppDimens.lg,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: .spaceBetween,
                          children: [
                            const Text(
                              'Task Description',
                              style: TextStyle(
                                fontSize: AppDimens.fontLg,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textBlack,
                              ),
                            ),
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(
                                  AppDimens.radiusMd,
                                ),
                              ),
                              child: IconButton(
                                onPressed: () async {
                                  String? conversationId =
                                      detail.conversationId;

                                  if (conversationId == null ||
                                      conversationId.isEmpty) {
                                    final clientId = detail.clientId;
                                    if (clientId == null || clientId.isEmpty) {
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'Cannot start chat: Seeker ID or Conversation ID is missing.',
                                            ),
                                          ),
                                        );
                                      }
                                      return;
                                    }

                                    try {
                                      final repo = ref.read(
                                        conversationRepositoryProvider,
                                      );
                                      final response = await repo
                                          .createConversation(
                                            recipientId: clientId,
                                            body:
                                                "Hi, I have a message regarding my booking.",
                                          );
                                      conversationId = response.id;
                                    } on DioException catch (e) {
                                      String message =
                                          e.response?.data['message'] ??
                                          "Something went wrong";
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(message),
                                          backgroundColor: Colors.redAccent,
                                        ),
                                      );
                                    } catch (e) {
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'Failed to start chat: $e',
                                            ),
                                          ),
                                        );
                                      }
                                      return;
                                    }
                                  }

                                  // 2. Navigate using your requested push route
                                  if (context.mounted) {
                                    context.push(
                                      RouteNames.chatGeneralConversation
                                          .replaceAll(
                                            ":conversationId",
                                            conversationId ?? "",
                                          ),
                                    );
                                  }
                                },
                                icon: SvgPicture.asset(
                                  "assets/icons/mobile/message_icon.svg",
                                  colorFilter: ColorFilter.mode(
                                    Colors.white,
                                    .srcIn,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppDimens.md),
                        Text(
                          detail.description ?? "No description provided",
                          style: const TextStyle(
                            fontSize: AppDimens.fontMd,
                            color: Color(0xFF828282),
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: AppDimens.xl),
                        _InfoRow(
                          label: 'Category',
                          value: detail.categoryName ?? 'N/A',
                        ),
                        const SizedBox(height: AppDimens.md),
                        _InfoRow(
                          label: 'Duration',
                          value: detail.durationLabel,
                          subValue: [
                            if (detail.durationFrom != null)
                              'From ${detail.durationFrom}',
                            if (detail.durationDays != null)
                              detail.durationDays,
                          ].where((e) => e != null && e.isNotEmpty).join(' - '),
                        ),
                        const SizedBox(height: AppDimens.md),
                        _InfoRow(
                          label: 'Location',
                          value: detail.locationText ?? 'N/A',
                        ),
                        const SizedBox(height: AppDimens.xl),
                        const Divider(color: Color(0xFFF2F2F2), thickness: 1),
                        if (detail.photoUrls.isNotEmpty) ...[
                          const SizedBox(height: AppDimens.xl),
                          const Text(
                            'Photos',
                            style: TextStyle(
                              fontSize: AppDimens.fontLg,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textBlack,
                            ),
                          ),
                          const SizedBox(height: AppDimens.md),
                          PhotoGallery(imageUrls: detail.photoUrls),
                        ],
                        const SizedBox(height: AppDimens.xl),
                      ],
                    ),
                  ),
                ),
                if (detail.isPending)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimens.screenHPadding,
                      vertical: AppDimens.lg,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        PrimaryButton(
                          label: 'Reject',
                          onPressed: isAnyActionLoading ? () {} : _reject,
                          isLoading: _rejectLoading.value,
                          color: const Color(0xFFFDEDED),
                          textColor: const Color(0xFFD32F2F),
                        ),
                        const SizedBox(height: AppDimens.md),
                        PrimaryButton(
                          label: 'Approve',
                          onPressed: isAnyActionLoading ? () {} : _approve,
                          isLoading: _approveLoading.value,
                          color: const Color(0xFF1B873F),
                          textColor: Colors.white,
                        ),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final String? subValue;

  const _InfoRow({required this.label, required this.value, this.subValue});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 90,
          child: Text(
            '$label :',
            style: const TextStyle(
              fontSize: AppDimens.fontMd,
              color: Color(0xFF828282),
            ),
          ),
        ),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: Text(
                  value,
                  style: const TextStyle(
                    fontSize: AppDimens.fontMd,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textBlack,
                  ),
                ),
              ),
              if (subValue != null && subValue!.isNotEmpty) ...[
                const SizedBox(width: AppDimens.sm),
                Flexible(
                  child: Text(
                    subValue!,
                    style: const TextStyle(
                      fontSize: AppDimens.fontSm,
                      color: Color(0xFF828282),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
