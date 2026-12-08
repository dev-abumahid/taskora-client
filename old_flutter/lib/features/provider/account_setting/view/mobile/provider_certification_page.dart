import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/validators.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/get_certifications_list/get_certifications_list_response_data.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/patch_certification/patch_certification_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/post_certification/post_certification_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_state/get_state_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_state/get_state_response_data.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_paginated_searchable_dropdown.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/app_bars/secondary_app_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/text_forms/dropdown_text_form_field.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/text_forms/primary_text_form_field.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

import '../../viewmodel/account_settings_provider_viewmodel.dart';

class ProviderCertificationPage extends ConsumerStatefulWidget {
  const ProviderCertificationPage({super.key});

  @override
  ConsumerState<ProviderCertificationPage> createState() =>
      _ProviderCertificationPageState();
}

class _ProviderCertificationPageState
    extends ConsumerState<ProviderCertificationPage> {
  final _certifications =
      ValueNotifier<List<GetCertificationsListResponseData?>>([]);
  final _isLoading = ValueNotifier<bool>(true);

  Future<void> _loadCertifications() async {
    _isLoading.value = true;
    final result = await ref
        .read(accountSettingsProviderViewModelProvider.notifier)
        .getCertificationList();
    if (mounted) {
      _certifications.value = result != null && result.isNotEmpty
          ? result
          : [null];
      _isLoading.value = false;
    }
  }

  @override
  void initState() {
    super.initState();
    _loadCertifications();
  }

  @override
  void dispose() {
    _certifications.dispose();
    _isLoading.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const SecondaryAppBar(title: 'Certification'),
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          padding: const EdgeInsets.only(
            left: AppDimens.screenHPadding,
            right: AppDimens.screenHPadding,
            top: AppDimens.md,
          ),
          child: ValueListenableBuilder<bool>(
            valueListenable: _isLoading,
            builder: (context, isLoading, _) {
              if (isLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              return ValueListenableBuilder<
                List<GetCertificationsListResponseData?>
              >(
                valueListenable: _certifications,
                builder: (context, certifications, _) {
                  return ListView.builder(
                    itemCount: certifications.length,
                    shrinkWrap: true,
                    itemBuilder: (context, index) {
                      return CertificationCard(
                        onReload: () => _loadCertifications(),
                        onAddPressed: () {
                          _certifications.value = [...certifications, null];
                        },
                        onCancelled: () {
                          final a = [...certifications];
                          a.removeAt(index);

                          _certifications.value = a;
                        },
                        certificate: certifications[index],
                        isLastCertificate: index == certifications.length - 1,
                      );
                    },
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class CertificationCard extends ConsumerStatefulWidget {
  final bool isLastCertificate;
  final GetCertificationsListResponseData? certificate;
  final VoidCallback onAddPressed;
  final VoidCallback onCancelled;
  final VoidCallback onReload;

  const CertificationCard({
    super.key,
    this.certificate,
    required this.onAddPressed,
    required this.onCancelled,
    required this.isLastCertificate,
    required this.onReload,
  });

  @override
  ConsumerState<CertificationCard> createState() => _CertificationCardState();
}

class _CertificationCardState extends ConsumerState<CertificationCard>
    with AutomaticKeepAliveClientMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _licenseNumberController = TextEditingController();
  final _postCodeController = TextEditingController();

  final _isLoading = ValueNotifier<bool>(false);
  final _isStatesLoading = ValueNotifier<bool>(false);
  final _statesFetchError = ValueNotifier<String?>(null);

  final _selectedStateId = ValueNotifier<String?>(null);
  final _selectedStateLabel = ValueNotifier<String?>(null);
  final _licenseTypeIndex = ValueNotifier<int>(-1);

  final _states = ValueNotifier<List<GetStateResponseData>>([]);

  final List<String> _licenseTypes = ["Professional", "Trade", "Business"];

  void _setFormData() {
    if (widget.certificate == null) return;
    _nameController.text = widget.certificate?.name ?? '';
    _licenseNumberController.text = widget.certificate?.licenseNumber ?? '';
    _postCodeController.text = widget.certificate?.postcode ?? '';

    if (widget.certificate?.state != null) {
      _selectedStateLabel.value = widget.certificate!.state;
    }

    if (widget.certificate?.licenseType != null) {
      _licenseTypeIndex.value = _licenseTypes.indexOf(
        widget.certificate!.licenseType!,
      );
    }
  }

  void _handleSubmissionResult(AsyncValue<void> result) {
    if (mounted) {
      if (result.hasError) {
        String errorMessage = 'An unexpected error occurred';

        if (result.error is DioException) {
          final dioError = result.error as DioException;
          errorMessage =
              dioError.response?.data?['message']?.toString() ??
              dioError.message ??
              errorMessage;
        } else {
          errorMessage = result.error.toString();
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMessage), backgroundColor: Colors.red),
        );
      } else {
        widget.onReload();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Certification saved successfully")),
        );
      }
    }
  }

  Future<void> _submitCertificate() async {
    if (!_formKey.currentState!.validate()) return;
    _isLoading.value = true;

    final licenseType = _licenseTypeIndex.value != -1
        ? _licenseTypes[_licenseTypeIndex.value]
        : null;
    final stateValue = _selectedStateLabel.value;

    if (widget.certificate != null) {
      final request = PatchCertificationRequest(
        id: widget.certificate!.id,
        name: _nameController.text,
        licenseNumber: _licenseNumberController.text,
        licenseType: licenseType,
        state: stateValue,
        postcode: _postCodeController.text,
      );
      final result = await ref
          .read(accountSettingsProviderViewModelProvider.notifier)
          .updateCertification(request: request);
      _handleSubmissionResult(result);
    } else {
      final request = PostCertificationRequest(
        name: _nameController.text,
        licenseNumber: _licenseNumberController.text,
        licenseType: licenseType!,
        state: stateValue!,
        postcode: _postCodeController.text,
      );
      final result = await ref
          .read(accountSettingsProviderViewModelProvider.notifier)
          .createCertification(request: request);
      _handleSubmissionResult(result);
    }
    _isLoading.value = false;
  }

  @override
  void initState() {
    super.initState();
    _setFormData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _licenseNumberController.dispose();
    _postCodeController.dispose();
    _isLoading.dispose();
    _isStatesLoading.dispose();
    _statesFetchError.dispose();
    _selectedStateId.dispose();
    _selectedStateLabel.dispose();
    _licenseTypeIndex.dispose();
    _states.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimens.md),
      margin: const EdgeInsets.only(bottom: AppDimens.lg),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppDimens.sm),
            PrimaryTextFormField(
              controller: _nameController,
              isRequired: true,
              label: 'Certification / License Name',
              hint: 'Electricians',
              validator: (value) =>
                  Validators.required(value, 'Certification / License Name'),
            ),
            const SizedBox(height: AppDimens.sm),
            PrimaryTextFormField(
              controller: _licenseNumberController,
              isRequired: true,
              label: 'License Number',
              hint: 'EAD 356 783 546',
              validator: (value) =>
                  Validators.required(value, 'License Number'),
            ),
            const SizedBox(height: AppDimens.sm),
            ValueListenableBuilder<int>(
              valueListenable: _licenseTypeIndex,
              builder: (context, typeIndex, _) {
                return DropdownTextFormField<int>(
                  label: 'License Type',
                  isRequired: true,
                  hint: 'Trades & Services',
                  value: typeIndex != -1 ? typeIndex : null,
                  items: _licenseTypes.asMap().entries.map((entry) {
                    return DropdownMenuItem<int>(
                      value: entry.key,
                      child: Text(entry.value),
                    );
                  }).toList(),
                  onChanged: (value) => _licenseTypeIndex.value = value ?? -1,
                  validator: (value) =>
                      value == null ? 'License Type is required' : null,
                );
              },
            ),
            const SizedBox(height: AppDimens.sm),
            ValueListenableBuilder<String?>(
              valueListenable: _selectedStateLabel,
              builder: (context, stateLabel, _) {
                return CustomPaginatedSearchableDropdown<GetStateResponseData>(
                  labelText: "State",
                  labelTextSize: AppDimens.fontLg,
                  labelWeight: FontWeight.w600,
                  labelTextColor: AppColors.textPrimary,
                  hintText: "Search and select state...",
                  isRequired: true,
                  defaultLabel: stateLabel,
                  itemLabel: (stateItem) => stateItem.label,
                  border: const BorderSide(
                    width: 1,
                    color: AppColors.cardBorder,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimens.md,
                    vertical: AppDimens.smMd,
                  ),
                  foregroundColor: Colors.black,
                  fontSize: AppDimens.fontMd,
                  onSearch: (query, page, limit) async {
                    final response = await ref
                        .read(accountSettingsProviderViewModelProvider.notifier)
                        .getStates(
                          request: GetStateRequest(
                            search: query,
                            page: page,
                            limit: limit,
                          ),
                        );
                    final list = response?.data?.items ?? [];
                    _states.value = list;
                    return list;
                  },
                  onItemSelected: (selectedState) {
                    _selectedStateId.value = selectedState.value;
                    _selectedStateLabel.value = selectedState.label;
                  },
                );
              },
            ),
            ValueListenableBuilder<String?>(
              valueListenable: _statesFetchError,
              builder: (context, statesFetchError, _) {
                if (statesFetchError == null) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    statesFetchError,
                    style: const TextStyle(
                      color: AppColors.error,
                      fontSize: AppDimens.fontSm,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: AppDimens.sm),
            PrimaryTextFormField(
              controller: _postCodeController,
              isRequired: true,
              label: 'Post Code',
              hint: 'enter',
              keyboardType: TextInputType.number,
              validator: (value) => Validators.required(value, 'Post Code'),
            ),
            const SizedBox(height: AppDimens.lg),
            ValueListenableBuilder<bool>(
              valueListenable: _isLoading,
              builder: (context, isLoading, _) {
                return PrimaryButton(
                  label: widget.certificate != null ? 'Update' : "Save",
                  isLoading: isLoading,
                  onPressed: _submitCertificate,
                );
              },
            ),
            if (widget.isLastCertificate)
              Column(
                children: [
                  if (widget.certificate == null) ...[
                    const SizedBox(height: AppDimens.md),

                    PrimaryButton(
                      label: 'Cancel',
                      onPressed: widget.onCancelled,
                      isOutlined: true,
                      textColor: AppColors.textSecondary,
                      borderSide: const BorderSide(color: AppColors.textHint),
                    ),
                  ],

                  ...[
                    const SizedBox(height: AppDimens.md),

                    PrimaryButton(
                      label: 'Add Another',
                      onPressed: widget.onAddPressed,
                      isOutlined: true,
                      prefixIcon: Icons.add,
                      textColor: AppColors.textSecondary,
                      borderSide: const BorderSide(color: AppColors.textHint),
                    ),
                  ],
                ],
              ),
          ],
        ),
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;
}
