import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/validators.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/get_employees/get_employees_response_data.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/patch_employee/patch_employee_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/post_employee/post_employee_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/viewmodel/account_settings_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/provider/provider_profile/view/mobile/widget/incomplete_profile_banner.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/text_forms/primary_text_form_field.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

class AddEmployeeTabView extends ConsumerStatefulWidget {
  final bool isProfileComplete;
  const AddEmployeeTabView({super.key, required this.isProfileComplete});

  @override
  ConsumerState<AddEmployeeTabView> createState() =>
      _EmployeeEditTabViewState();
}

class _EmployeeEditTabViewState extends ConsumerState<AddEmployeeTabView> {
  final _employees = ValueNotifier<List<GetEmployeeResponseData?>>([]);
  final _isLoading = ValueNotifier<bool>(true);

  Future<void> _loadEmployees() async {
    _isLoading.value = true;
    final result = await ref
        .read(accountSettingsViewModelProvider.notifier)
        .getEmployees();
    if (mounted) {
      _employees.value = result != null && result.isNotEmpty ? result : [null];
      _isLoading.value = false;
    }
  }

  void _removeLastEmployee() {
    if (_employees.value.length > 1) {
      final updatedList = List<GetEmployeeResponseData?>.from(_employees.value);
      updatedList.removeLast();
      _employees.value = updatedList;
    }
  }

  @override
  void initState() {
    super.initState();
    _loadEmployees();
  }

  @override
  void dispose() {
    _employees.dispose();
    _isLoading.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.screenHPadding),
      child: Column(
        children: [
          IncompleteProfileBanner(isProfileCompleted: widget.isProfileComplete),
          Expanded(
            child: ValueListenableBuilder<bool>(
              valueListenable: _isLoading,
              builder: (context, isLoading, _) {
                if (isLoading)
                  return const Center(child: CircularProgressIndicator());
                return ValueListenableBuilder<List<GetEmployeeResponseData?>>(
                  valueListenable: _employees,
                  builder: (context, employees, _) {
                    return ListView.builder(
                      itemCount: employees.length,
                      shrinkWrap: true,
                      itemBuilder: (context, index) {
                        return EmployeeCard(
                          onReload: () => _loadEmployees(),
                          isProfileComplete: widget.isProfileComplete,
                          onAddPressed: () {
                            _employees.value = [...employees, null];
                          },
                          onCancelPressed: _removeLastEmployee,
                          employee: employees[index],
                          isLastEmployee: index == employees.length - 1,
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class EmployeeCard extends ConsumerStatefulWidget {
  final bool isLastEmployee;
  final bool isProfileComplete;
  final GetEmployeeResponseData? employee;
  final VoidCallback onAddPressed;
  final VoidCallback onCancelPressed;
  final VoidCallback onReload;

  const EmployeeCard({
    super.key,
    this.employee,
    required this.isProfileComplete,
    required this.onAddPressed,
    required this.onCancelPressed,
    required this.isLastEmployee,
    required this.onReload,
  });

  @override
  ConsumerState<EmployeeCard> createState() => _EmployeeCardState();
}

class _EmployeeCardState extends ConsumerState<EmployeeCard>
    with AutomaticKeepAliveClientMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _designationController = TextEditingController();

  final _isSaving = ValueNotifier<bool>(false);
  final _isDeleting = ValueNotifier<bool>(false);

  void _setFormData() {
    if (widget.employee == null) return;
    _nameController.text = widget.employee?.name ?? '';
    _designationController.text = widget.employee?.designation ?? '';
  }

  void _handleSubmissionResult(AsyncValue<void> result) {
    if (mounted) {
      if (result.hasError) {
        String errorMessage = "Failed to save employee.";
        if (result.error is DioException) {
          final dioError = result.error as DioException;
          final statusCode = dioError.response?.statusCode;
          if (statusCode == 400 || statusCode == 404) {
            errorMessage = "Something went wrong.";
          }
        } else {
          errorMessage = result.error.toString();
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMessage), backgroundColor: Colors.red),
        );
      } else {
        widget.onReload();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Employee saved successfully")),
        );
      }
    }
  }

  Future<void> _submitEmployee() async {
    if (!_formKey.currentState!.validate()) return;
    _isSaving.value = true;

    if (widget.employee != null) {
      final request = PatchEmployeeRequest(
        id: widget.employee!.id,
        name: _nameController.text,
        designation: _designationController.text,
        avatarUrl: widget.employee!.avatarUrl,
      );
      final result = await ref
          .read(accountSettingsViewModelProvider.notifier)
          .updateEmployee(request: request);
      _handleSubmissionResult(result);
    } else {
      final request = PostEmployeeRequest(
        name: _nameController.text,
        designation: _designationController.text,
      );
      final result = await ref
          .read(accountSettingsViewModelProvider.notifier)
          .createEmployee(request: request);
      _handleSubmissionResult(result);
    }
    _isSaving.value = false;
  }

  Future<void> _deleteEmployee() async {
    if (widget.employee == null) return;
    _isDeleting.value = true;
    final result = await ref
        .read(accountSettingsViewModelProvider.notifier)
        .deleteEmployee(id: widget.employee!.id);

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
        widget.onReload();
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Employee removed")));
      }
    }
    _isDeleting.value = false;
  }

  @override
  void initState() {
    super.initState();
    _setFormData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _designationController.dispose();
    _isSaving.dispose();
    _isDeleting.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final isNewEmployee = widget.employee == null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimens.md),
      margin: const EdgeInsets.only(bottom: AppDimens.lg),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PrimaryTextFormField(
              controller: _nameController,
              isRequired: true,
              label: 'Name',
              hint: 'New Star Company',
              validator: Validators.name,
            ),
            const SizedBox(height: AppDimens.sm),
            PrimaryTextFormField(
              controller: _designationController,
              isRequired: true,
              label: 'Designation',
              hint: '10154803',
              validator: (value) => Validators.required(value, 'Designation'),
            ),
            const SizedBox(height: AppDimens.lg),
            Row(
              children: [
                Expanded(
                  child: ValueListenableBuilder<bool>(
                    valueListenable: _isSaving,
                    builder: (context, isSaving, _) {
                      return PrimaryButton(
                        label: isNewEmployee ? "Save" : "Update",
                        isLoading: isSaving,
                        onPressed: widget.isProfileComplete
                            ? _submitEmployee
                            : () {},
                        color: widget.isProfileComplete
                            ? AppColors.primary
                            : AppColors.textGrey100,
                      );
                    },
                  ),
                ),

                // Outlined 'Remove' for saved cards OR 'Cancel' for newly added unsaved card
                if (!isNewEmployee) ...[
                  const SizedBox(width: AppDimens.md),
                  Expanded(
                    child: ValueListenableBuilder<bool>(
                      valueListenable: _isDeleting,
                      builder: (context, isDeleting, _) {
                        return PrimaryButton(
                          label: 'Remove',
                          isLoading: isDeleting,
                          onPressed: _deleteEmployee,
                          isOutlined: true,
                          textColor: Colors.redAccent,
                          borderSide: const BorderSide(color: Colors.redAccent),
                        );
                      },
                    ),
                  ),
                ] else if (widget.isLastEmployee) ...[
                  const SizedBox(width: AppDimens.md),
                  Expanded(
                    child: PrimaryButton(
                      label: 'Cancel',
                      onPressed: widget.onCancelPressed,
                      isOutlined: true,
                      textColor: AppColors.textSecondary,
                      borderSide: const BorderSide(color: AppColors.textHint),
                    ),
                  ),
                ],
              ],
            ),
            if (widget.isLastEmployee && !isNewEmployee)
              Column(
                children: [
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
              ),
          ],
        ),
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;
}
