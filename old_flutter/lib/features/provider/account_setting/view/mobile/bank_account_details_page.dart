import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/validators.dart';
import 'package:service_marketplace_au_frontend/features/common/completeness/viewmodel/profile_provider_completeness_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/patch_bank_details/patch_bank_details_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/post_bank_details/post_bank_details_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/view/web/widget/connect_stripe_view.dart';
import 'package:service_marketplace_au_frontend/features/provider/verification/model/verification_case.dart';
import 'package:service_marketplace_au_frontend/features/provider/verification/viewmodel/verification_viewmodel.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/app_bars/secondary_app_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/text_forms/primary_text_form_field.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

import '../../viewmodel/account_settings_provider_viewmodel.dart';

class BankAccountDetailsPage extends ConsumerStatefulWidget {
  const BankAccountDetailsPage({super.key});

  @override
  ConsumerState<BankAccountDetailsPage> createState() =>
      _BankAccountDetailsPageState();
}

class _BankAccountDetailsPageState
    extends ConsumerState<BankAccountDetailsPage> {
  final _formKey = GlobalKey<FormState>();
  final _bankNameController = TextEditingController();
  final _accountHolderNameController = TextEditingController();
  final _accountNumberController = TextEditingController();
  final _bsbNumberController = TextEditingController();

  final _isLoading = ValueNotifier<bool>(false);
  final _submissionLoading = ValueNotifier<bool>(false);
  final _isEditMode = ValueNotifier<bool>(false);
  VerificationCase? verificationCase;

  Future<void> _loadBankDetails() async {
    _isLoading.value = true;

    await ref.read(providerCompletenessViewModelProvider.notifier).refresh();

    // 3. Fetch explicit verification case to get the isVerified boolean flag
    final fetchedCase = await ref
        .read(verificationViewModelProvider.notifier)
        .getCase();
    if (!mounted) return;
    setState(() {
      verificationCase = fetchedCase;
    });

    await ref
        .read(accountSettingsProviderViewModelProvider.notifier)
        .getBankDetail()
        .then((data) {
          _bankNameController.text = data?.bankName ?? '';
          _accountHolderNameController.text = data?.accountHolderName ?? '';
          _accountNumberController.text = data?.accountNumber ?? '';
          _bsbNumberController.text = data?.bsbNumber ?? '';
          _isEditMode.value = true;
          _isLoading.value = false;
        });
  }

  Future<void> _saveBankDetails() async {
    if (!_formKey.currentState!.validate()) return;
    _submissionLoading.value = true;

    try {
      if (_isEditMode.value) {
        final data = await ref
            .read(accountSettingsProviderViewModelProvider.notifier)
            .updateBankDetail(
              request: PatchBankDetailsRequest(
                bankName: _bankNameController.text,
                accountHolderName: _accountHolderNameController.text,
                accountNumber: _accountNumberController.text,
                bsbNumber: _bsbNumberController.text,
              ),
            );

        if (!mounted) return;

        if (data?.data != null) {
          ref.read(providerCompletenessViewModelProvider.notifier).refresh();

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Bank details saved successfully"),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Failed to save bank details"),
              backgroundColor: Colors.red,
            ),
          );
        }
      } else {
        final data = await ref
            .read(accountSettingsProviderViewModelProvider.notifier)
            .createBankDetail(
              request: PostBankDetailsRequest(
                bankName: _bankNameController.text,
                accountHolderName: _accountHolderNameController.text,
                accountNumber: _accountNumberController.text,
                bsbNumber: _bsbNumberController.text,
              ),
            );

        if (!mounted) return;

        if (data?.data != null) {
          ref.read(providerCompletenessViewModelProvider.notifier).refresh();

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Bank details saved successfully"),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Failed to save bank details"),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } on DioException catch (e) {
      if (!mounted) return;

      final errorMessage =
          e.response?.data?['message']?.toString() ??
          e.message ??
          'An unexpected network error occurred';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage), backgroundColor: Colors.red),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("An unexpected error occurred: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      _submissionLoading.value = false;
    }
  }

  @override
  void initState() {
    super.initState();
    Future.microtask(() => _loadBankDetails());
  }

  @override
  void dispose() {
    _bankNameController.dispose();
    _accountNumberController.dispose();
    _bsbNumberController.dispose();
    _accountHolderNameController.dispose();
    _isLoading.dispose();
    _submissionLoading.dispose();
    _isEditMode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final completenessAsync = ref.watch(providerCompletenessViewModelProvider);

    final isStripeLocked = completenessAsync.when(
      data: (completenessData) {
        if (completenessData != null) {
          final isProfileDone = completenessData.profile == "completed";
          final isBankDone = completenessData.bankDetail == "completed";
          final isVerificationDone =
              completenessData.verification == "completed";
          final isCaseVerified = verificationCase?.status == "approved";

          return !(isProfileDone &&
              isBankDone &&
              isVerificationDone &&
              isCaseVerified);
        }
        return true;
      },
      loading: () => true,
      error: (_, __) => true,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const SecondaryAppBar(title: 'Bank Account Details'),
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.screenHPadding,
            vertical: AppDimens.md,
          ),
          child: ValueListenableBuilder<bool>(
            valueListenable: _isLoading,
            builder: (context, isLoading, child) {
              if (isLoading)
                return const Center(child: CircularProgressIndicator());
              return SingleChildScrollView(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(height: AppDimens.sm),
                      PrimaryTextFormField(
                        controller: _bankNameController,
                        isRequired: true,
                        label: "Bank Name",
                        hint: 'Bank Name',
                        validator: (value) =>
                            Validators.required(value, 'Bank Name'),
                      ),
                      const SizedBox(height: AppDimens.lg),
                      PrimaryTextFormField(
                        controller: _accountNumberController,
                        isRequired: true,
                        label: "Account Number",
                        hint: '**********1234',
                        keyboardType: TextInputType.number,
                        validator: (value) =>
                            Validators.required(value, 'Account Number'),
                      ),
                      const SizedBox(height: AppDimens.lg),
                      PrimaryTextFormField(
                        controller: _bsbNumberController,
                        isRequired: true,
                        label: 'BSB Number',
                        hint: 'enter',
                        keyboardType: TextInputType.number,
                        validator: (value) =>
                            Validators.required(value, 'BSB Number'),
                      ),
                      const SizedBox(height: AppDimens.lg),
                      PrimaryTextFormField(
                        controller: _accountHolderNameController,
                        isRequired: true,
                        label: 'Account Holder Name',
                        hint: 'Victoria',
                        validator: (value) =>
                            Validators.required(value, 'Account Holder Name'),
                      ),
                      const SizedBox(height: AppDimens.xl2),
                      ValueListenableBuilder<bool>(
                        valueListenable: _submissionLoading,
                        builder: (context, submissionIsLoading, child) {
                          return PrimaryButton(
                            label: 'Save',
                            isLoading: submissionIsLoading,
                            onPressed: _saveBankDetails,
                          );
                        },
                      ),
                      const SizedBox(height: AppDimens.md),
                      ConnectStripeView(isLocked: isStripeLocked),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
