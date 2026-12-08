import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/validators.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/patch_work_info/patch_work_info_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/post_work_info/post_work_info_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/viewmodel/account_settings_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/provider/provider_profile/view/mobile/widget/incomplete_profile_banner.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/text_forms/primary_text_form_field.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

class WorkInfoTabView extends ConsumerStatefulWidget {
  final bool isProfileComplete;
  const WorkInfoTabView({super.key, required this.isProfileComplete});

  @override
  ConsumerState<WorkInfoTabView> createState() => _WorkEditTabViewState();
}

class _WorkEditTabViewState extends ConsumerState<WorkInfoTabView> {
  final _formKey = GlobalKey<FormState>();
  final _businessNameController = TextEditingController();
  final _abnController = TextEditingController();
  final _acnController = TextEditingController();

  final _isLoading = ValueNotifier<bool>(true);
  final _isSaving = ValueNotifier<bool>(false);
  final _hasExisting = ValueNotifier<bool>(false);

  Future<void> _loadInitialData() async {
    _isLoading.value = true;
    try {
      final data = await ref
          .read(accountSettingsViewModelProvider.notifier)
          .getWorkInfo();
      if (data != null && mounted) {
        _businessNameController.text = data.businessName ?? '';
        _abnController.text = data.abn ?? '';
        _acnController.text = data.acn ?? '';
        _hasExisting.value = true;
      }
    } finally {
      if (mounted) _isLoading.value = false;
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    _isSaving.value = true;

    try {
      final AsyncValue<void> result;
      if (_hasExisting.value) {
        result = await ref
            .read(accountSettingsViewModelProvider.notifier)
            .updateWorkInfo(
              request: PatchWorkInfoRequest(
                businessName: _businessNameController.text.isEmpty
                    ? null
                    : _businessNameController.text,
                abn: _abnController.text.isEmpty ? null : _abnController.text,
                acn: _acnController.text.isEmpty ? null : _acnController.text,
              ),
            );
      } else {
        result = await ref
            .read(accountSettingsViewModelProvider.notifier)
            .saveWorkInfo(
              request: PostWorkInfoRequest(
                businessName: _businessNameController.text.isEmpty
                    ? null
                    : _businessNameController.text,
                abn: _abnController.text.isEmpty ? null : _abnController.text,
                acn: _acnController.text.isEmpty ? null : _acnController.text,
              ),
            );
      }

      if (mounted) {
        if (result.hasError) {
          String msg = "Something went wrong";
          final error = result.error;
          if (error is DioException && error.response?.data != null) {
            msg = error.response?.data['message'] ?? msg;
          } else if (error != null) {
            msg = error.toString();
          }
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(msg), backgroundColor: Colors.red),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Work info saved successfully")),
          );
          _hasExisting.value = true;
        }
      }
    } finally {
      if (mounted) _isSaving.value = false;
    }
  }

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  @override
  void dispose() {
    _businessNameController.dispose();
    _abnController.dispose();
    _acnController.dispose();
    _isLoading.dispose();
    _isSaving.dispose();
    _hasExisting.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: _isLoading,
      builder: (context, loading, _) {
        if (loading) {
          return const Center(child: CircularProgressIndicator());
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimens.md),
          child: Form(
            key: _formKey,
            child: Column(
              spacing: AppDimens.md,
              children: [
                IncompleteProfileBanner(
                  isProfileCompleted: widget.isProfileComplete,
                ),
                PrimaryTextFormField(
                  controller: _businessNameController,
                  label: "Company Name",
                  hint: "Your Company",
                  isRequired: true,
                  validator: (val) => Validators.required(val, 'Company Name'),
                ),
                PrimaryTextFormField(
                  controller: _abnController,
                  label: "Australian Business Number (ABN)",
                  hint: "e.g. 12345678901",
                  isRequired: true,
                  keyboardType: TextInputType.number,
                  validator: (val) => Validators.required(val, 'ABN'),
                ),
                PrimaryTextFormField(
                  controller: _acnController,
                  label: "Australian Company Number (ACN)",
                  hint: "e.g. 101234567",
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: AppDimens.md),
                ValueListenableBuilder<bool>(
                  valueListenable: _isSaving,
                  builder: (context, saving, _) {
                    return PrimaryButton(
                      label: "Save",
                      isLoading: saving,
                      onPressed: widget.isProfileComplete ? _submit : () {},
                      color: widget.isProfileComplete
                          ? AppColors.primary
                          : AppColors.textGrey100,
                      width: double.infinity,
                    );
                  },
                ),
                const SizedBox(height: AppDimens.xl),
              ],
            ),
          ),
        );
      },
    );
  }
}
