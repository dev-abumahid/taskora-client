import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/viewmodel/service_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_star_rating.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/app_bars/secondary_app_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/text_forms/primary_text_form_field.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

class ServiceReviewPage extends ConsumerStatefulWidget {
  final String serviceId;
  final String providerName;
  final String serviceName;

  const ServiceReviewPage({
    super.key,
    required this.serviceId,
    required this.providerName,
    required this.serviceName,
  });

  @override
  ConsumerState<ServiceReviewPage> createState() => _ServiceReviewPageState();
}

class _ServiceReviewPageState extends ConsumerState<ServiceReviewPage> {
  final _commentController = TextEditingController();
  final _deliveredOnBudget = ValueNotifier<bool?>(null);
  final _deliveredOnTime = ValueNotifier<bool?>(null);
  final _rating = ValueNotifier<int>(4);

  @override
  void dispose() {
    _commentController.dispose();
    _deliveredOnBudget.dispose();
    _deliveredOnTime.dispose();
    _rating.dispose();
    super.dispose();
  }

  Future<void> _submitReview() async {
    if (_deliveredOnBudget.value == null || _deliveredOnTime.value == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please answer both questions.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    try {
      await ref
          .read(serviceDetailViewModelProvider.notifier)
          .onLeaveAReviewClicked(
            serviceId: widget.serviceId,
            rating: _rating.value,
            deliveredOnBudget: _deliveredOnBudget.value!,
            deliveredOnTime: _deliveredOnTime.value!,
            comment: _commentController.text,
          );
      if (mounted) {
        context.pop(true);
      }
    } on DioException catch (e) {
      String message = e.response?.data['message'] ?? "Something went wrong";
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(serviceDetailViewModelProvider);

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const SecondaryAppBar(title: 'Leave a Review'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.screenHPadding,
            vertical: AppDimens.screenVPadding,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RichText(
                text: TextSpan(
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: AppDimens.fontLg,
                    height: 1.5,
                  ),
                  children: [
                    const TextSpan(text: 'Rate '),
                    TextSpan(
                      text: widget.providerName,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const TextSpan(text: ' for the project '),
                    TextSpan(
                      text: widget.serviceName,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimens.xl),

              ValueListenableBuilder<bool?>(
                valueListenable: _deliveredOnBudget,
                builder: (context, val, _) {
                  return _buildQuestionSection(
                    question: 'Was this delivered on budget?',
                    value: val,
                    onChanged: (newVal) => _deliveredOnBudget.value = newVal,
                  );
                },
              ),
              const SizedBox(height: AppDimens.lg),

              ValueListenableBuilder<bool?>(
                valueListenable: _deliveredOnTime,
                builder: (context, val, _) {
                  return _buildQuestionSection(
                    question: 'Was this delivered on time?',
                    value: val,
                    onChanged: (newVal) => _deliveredOnTime.value = newVal,
                  );
                },
              ),
              const SizedBox(height: AppDimens.lg),

              const Text(
                'Your Rating',
                style: TextStyle(
                  fontSize: AppDimens.fontLg,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppDimens.sm),
              ValueListenableBuilder<int>(
                valueListenable: _rating,
                builder: (context, val, _) {
                  return CustomStarRating(
                    rating: val,
                    size: 28,
                    spacing: 4,
                    onChanged: (rating) => _rating.value = rating,
                  );
                },
              ),

              const SizedBox(height: AppDimens.xl),
              PrimaryTextFormField(
                controller: _commentController,
                hint: 'Comment',
                maxLines: 5,
              ),
              const SizedBox(height: AppDimens.xl3),
              PrimaryButton(
                label: 'Leave a Review',
                isLoading: state.isLoading,
                onPressed: _submitReview,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuestionSection({
    required String question,
    required bool? value,
    required ValueChanged<bool?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          question,
          style: const TextStyle(
            fontSize: AppDimens.fontMd,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppDimens.xs),
        RadioGroup<bool>(
          groupValue: value,
          onChanged: onChanged,
          child: Row(
            children: [
              _GroupRadio<bool>(value: true, label: 'Yes'),
              const SizedBox(width: AppDimens.lg),
              _GroupRadio<bool>(value: false, label: 'No'),
            ],
          ),
        ),
      ],
    );
  }
}

class RadioGroup<T> extends InheritedWidget {
  final T? groupValue;
  final ValueChanged<T?> onChanged;

  const RadioGroup({
    super.key,
    required this.groupValue,
    required this.onChanged,
    required super.child,
  });

  static RadioGroup<T>? of<T>(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<RadioGroup<T>>();
  }

  @override
  bool updateShouldNotify(RadioGroup<T> oldWidget) =>
      groupValue != oldWidget.groupValue || onChanged != oldWidget.onChanged;
}

class _GroupRadio<T> extends StatelessWidget {
  final T value;
  final String label;

  const _GroupRadio({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final group = RadioGroup.of<T>(context);
    return InkWell(
      onTap: group?.onChanged != null ? () => group!.onChanged(value) : null,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Radio<T>(
            value: value,
            groupValue: group?.groupValue,
            onChanged: group?.onChanged,
            activeColor: AppColors.primary,
            visualDensity: const VisualDensity(
              horizontal: VisualDensity.minimumDensity,
              vertical: VisualDensity.minimumDensity,
            ),
          ),
          const SizedBox(width: AppDimens.sm),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: AppDimens.fontMd,
            ),
          ),
        ],
      ),
    );
  }
}
