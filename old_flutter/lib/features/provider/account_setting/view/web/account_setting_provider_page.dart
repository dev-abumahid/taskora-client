import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/common/completeness/viewmodel/profile_provider_completeness_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/view/web/widget/connect_stripe_view.dart';
import 'package:service_marketplace_au_frontend/features/provider/verification/model/verification_case.dart';
import 'package:service_marketplace_au_frontend/features/provider/verification/viewmodel/verification_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/view/web/widget/form_box.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/view/web/widget/notification_tab_view.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/view/web/widget/password_tab_view.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_paginated_searchable_dropdown.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/get_certifications_list/get_certifications_list_response_data.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/patch_bank_details/patch_bank_details_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/patch_certification/patch_certification_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/post_bank_details/post_bank_details_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/post_certification/post_certification_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/viewmodel/account_settings_provider_viewmodel.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_state/get_state_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_state/get_state_response_data.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_combo_box.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_input_box.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/page_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/view/web/profile_tab_view_provider.dart';
import 'package:service_marketplace_au_frontend/features/provider/verification/view/web/verification_tab_view.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProviderAccountSettingPage extends ConsumerWidget {
  final int gotoTabIndex;
  const ProviderAccountSettingPage({super.key, required this.gotoTabIndex});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.all(AppDimens.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppDimens.xl,
        children: [
          PageBar(title: "Account Settings"),
          _AccountSettingsTabs(gotoTabIndex: gotoTabIndex),
        ],
      ),
    );
  }
}

class _AccountSettingsTabs extends ConsumerWidget {
  final int gotoTabIndex;

  const _AccountSettingsTabs({this.gotoTabIndex = 0});

  bool _isTabRestricted(int index, bool isProfileComplete) {
    const restrictedIndices = {1, 2, 4};
    return !isProfileComplete && restrictedIndices.contains(index);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final completenessAsync = ref.watch(providerCompletenessViewModelProvider);

    final isProfileComplete = completenessAsync.when(
      data: (data) => data?.profile == "completed",
      loading: () => true,
      error: (_, __) => false,
    );

    return DefaultTabController(
      length: 6,
      initialIndex: gotoTabIndex.clamp(0, 5),
      child: Builder(
        builder: (context) {
          return Expanded(
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: const Color.fromRGBO(235, 240, 250, 1),
                    borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                  ),
                  child: TabBar(
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,
                    labelPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: AppDimens.xs,
                    ),
                    indicatorColor: AppColors.primary,
                    indicatorSize: TabBarIndicatorSize.tab,
                    labelStyle: const TextStyle(
                      fontSize: AppDimens.fontLg,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF0E0E0E),
                    ),
                    unselectedLabelStyle: const TextStyle(
                      color: Color(0xFF0E0E0E),
                      fontSize: AppDimens.fontLg,
                      fontWeight: FontWeight.w500,
                    ),
                    tabs: const [
                      _Tab(title: 'Profile'),
                      _Tab(title: 'Verification'),
                      _Tab(title: 'Certification'),
                      _Tab(title: 'Password'),
                      _Tab(title: 'Bank Account'),
                      _Tab(title: 'Notifications'),
                    ],
                  ),
                ),
                const SizedBox(height: AppDimens.lg),
                Expanded(
                  child: KeyedSubtree(
                    key: ValueKey(
                      Supabase.instance.client.auth.currentUser?.id ?? 'guest',
                    ),
                    child: TabBarView(
                      children: [
                        const ProviderProfileTabView(),
                        _buildProtectedTab(
                          context,
                          index: 1,
                          isProfileComplete: isProfileComplete,
                          child: const VerificationTabView(),
                        ),
                        _buildProtectedTab(
                          context,
                          index: 2,
                          isProfileComplete: isProfileComplete,
                          child: const _CertificationTabView(),
                        ),
                        const PasswordTabView(),
                        _buildProtectedTab(
                          context,
                          index: 4,
                          isProfileComplete: isProfileComplete,
                          child: _BankAccountTabView(
                            goTab: (index) {
                              DefaultTabController.of(context).animateTo(index);
                            },
                          ),
                        ),
                        const NotificationTabView(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildProtectedTab(
    BuildContext context, {
    required int index,
    required bool isProfileComplete,
    required Widget child,
  }) {
    if (_isTabRestricted(index, isProfileComplete)) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock_outline, size: 48, color: Colors.grey),
            const SizedBox(height: AppDimens.md),
            const Text(
              'Complete your profile first to proceed',
              style: TextStyle(
                fontSize: AppDimens.fontLg,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppDimens.md),
            PrimaryButton(
              onPressed: () {
                DefaultTabController.of(context).animateTo(0);
              },
              label: 'Go to Profile',
              width: 260,
              height: 40,
            ),
          ],
        ),
      );
    }
    return child;
  }
}

class _CertificationTabView extends ConsumerStatefulWidget {
  const _CertificationTabView();

  @override
  ConsumerState<_CertificationTabView> createState() =>
      _CertificationTabViewState();
}

class _CertificationTabViewState extends ConsumerState<_CertificationTabView> {
  List<GetCertificationsListResponseData> _certifications = [];
  bool _isLoading = true;
  final List<Key> _newFormKeys = [];

  @override
  void initState() {
    super.initState();
    _loadCertifications();
  }

  Future<void> _loadCertifications() async {
    final result = await ref
        .read(accountSettingsProviderViewModelProvider.notifier)
        .getCertificationList();
    if (mounted) {
      setState(() {
        _certifications = result ?? [];
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());

    final isMobile = LayoutUtils.isMobileOrTablet(context);

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppDimens.md),
        child: Align(
          alignment: Alignment.centerLeft,
          child: FormBox(
            title: "Certifications",
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_certifications.isEmpty && _newFormKeys.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8.0,
                        vertical: AppDimens.lg,
                      ),
                      child: Text("No Certifications found"),
                    ),
                  ),
                ..._certifications.map(
                  (cert) => Padding(
                    padding: const EdgeInsets.only(bottom: AppDimens.xl),
                    child: _CertificationForm(
                      certification: cert,
                      isEditMode: true,
                      onSaved: _loadCertifications,
                    ),
                  ),
                ),
                ..._newFormKeys.map(
                  (key) => Padding(
                    padding: const EdgeInsets.only(bottom: AppDimens.xl),
                    child: _CertificationForm(
                      key: key,
                      isEditMode: false,
                      onSaved: () {
                        setState(() => _newFormKeys.remove(key));
                        _loadCertifications();
                      },
                      onCancel: () => setState(() => _newFormKeys.remove(key)),
                    ),
                  ),
                ),

                // ── ADAPTIVE BUTTON LAYOUT USING FLEX ──
                Flex(
                  direction: isMobile ? Axis.vertical : Axis.horizontal,
                  crossAxisAlignment: isMobile
                      ? CrossAxisAlignment.stretch
                      : CrossAxisAlignment.start,
                  children: [
                    isMobile
                        ? PrimaryButton(
                            height: 50,
                            isOutlined: true,
                            label: "Add Another",
                            prefixIcon: Icons.add,
                            onPressed: () =>
                                setState(() => _newFormKeys.add(UniqueKey())),
                          )
                        : SizedBox(
                            width: 200,
                            child: PrimaryButton(
                              height: 50,
                              isOutlined: true,
                              label: "Add Another",
                              prefixIcon: Icons.add,
                              onPressed: () =>
                                  setState(() => _newFormKeys.add(UniqueKey())),
                            ),
                          ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CertificationForm extends ConsumerStatefulWidget {
  final GetCertificationsListResponseData? certification;
  final bool isEditMode;
  final VoidCallback onSaved;
  final VoidCallback? onCancel;

  const _CertificationForm({
    super.key,
    this.certification,
    required this.isEditMode,
    required this.onSaved,
    this.onCancel,
  });

  @override
  ConsumerState<_CertificationForm> createState() => _CertificationFormState();
}

class _CertificationFormState extends ConsumerState<_CertificationForm> {
  final _nameController = TextEditingController();
  final _licenseNumberController = TextEditingController();
  final _postcodeController = TextEditingController();

  final List<String> _licenseTypes = ["Professional", "Trade", "Business"];

  int _licenseTypeIndex = -1;
  String? _selectedStateLabel;

  String? _nameError;
  String? _licenseError;
  String? _stateError;
  String? _typeError;
  String? _postcodeError;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    if (widget.certification != null) {
      _nameController.text = widget.certification!.name ?? "";
      _licenseNumberController.text = widget.certification!.licenseNumber ?? "";
      _postcodeController.text = widget.certification!.postcode ?? "";
      _licenseTypeIndex = _licenseTypes.indexOf(
        widget.certification!.licenseType ?? "",
      );
      _selectedStateLabel = widget.certification!.state;
    }
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    setState(() {
      _nameError = _nameController.text.isEmpty ? "Required" : null;
      _licenseError = _licenseNumberController.text.isEmpty ? "Required" : null;
      _stateError =
          (_selectedStateLabel == null || _selectedStateLabel!.isEmpty)
          ? "Required"
          : null;
      _typeError = _licenseTypeIndex == -1 ? "Required" : null;
      _postcodeError = _postcodeController.text.isEmpty ? "Required" : null;
    });

    if (_nameError != null ||
        _licenseError != null ||
        _stateError != null ||
        _typeError != null ||
        _postcodeError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please fill all required fields correctly."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    setState(() => _isSubmitting = true);
    try {
      if (widget.isEditMode) {
        final request = PatchCertificationRequest(
          id: widget.certification!.id,
          name: _nameController.text,
          licenseNumber: _licenseNumberController.text,
          licenseType: _licenseTypeIndex != -1
              ? _licenseTypes[_licenseTypeIndex]
              : null,
          state: _selectedStateLabel,
          postcode: _postcodeController.text,
        );
        final result = await ref
            .read(accountSettingsProviderViewModelProvider.notifier)
            .updateCertification(request: request);
        _handleSubmissionResult(result);
      } else {
        final request = PostCertificationRequest(
          name: _nameController.text,
          licenseNumber: _licenseNumberController.text,
          licenseType: _licenseTypes[_licenseTypeIndex],
          state: _selectedStateLabel ?? "",
          postcode: _postcodeController.text,
        );
        final result = await ref
            .read(accountSettingsProviderViewModelProvider.notifier)
            .createCertification(request: request);
        _handleSubmissionResult(result);
      }
    } on DioException catch (e) {
      if (mounted) {
        String message = e.response?.data['message'] ?? "Somethings went wrong";
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _handleSubmissionResult(AsyncValue<void> result) {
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
        ref.read(providerCompletenessViewModelProvider.notifier).refresh();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Certification saved successfully")),
        );
        widget.onSaved();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = LayoutUtils.isMobileOrTablet(context);

    // Primary & Secondary Action buttons with explicit width on desktop
    final actionButtons = [
      SizedBox(
        width: isMobile ? double.infinity : 140,
        child: PrimaryButton(
          height: 45,
          label: widget.isEditMode ? "Update" : "Save",
          isLoading: _isSubmitting,
          onPressed: _submit,
        ),
      ),
      if (!widget.isEditMode) ...[
        SizedBox(
          width: isMobile ? double.infinity : 140,
          child: PrimaryButton(
            height: 45,
            isOutlined: true,
            label: "Cancel",
            onPressed: (widget.onCancel ?? () {}),
          ),
        ),
      ],
    ];

    final stateDropdownWidget =
        CustomPaginatedSearchableDropdown<GetStateResponseData>(
          labelText: "State",
          hintText: "Search state...",
          defaultLabel: _selectedStateLabel ?? "Select state",
          isRequired: true,
          errorText: _stateError,
          borderRadius: 8.0,
          border: const BorderSide(width: 1, color: AppColors.cardBorder),
          onSearch: (query, page, limit) async {
            final response = await ref
                .read(accountSettingsProviderViewModelProvider.notifier)
                .getStates(
                  request: GetStateRequest(
                    limit: limit,
                    page: page,
                    search: query.isEmpty ? null : query,
                  ),
                );
            return response?.data?.items ?? [];
          },
          itemLabel: (item) => item.label,
          onItemSelected: (item) {
            setState(() {
              _selectedStateLabel = item.label;
              _stateError = null;
            });
          },
          onCleared: () {
            setState(() {
              _selectedStateLabel = null;
            });
          },
        );

    final postCodeInputWidget = CustomInputBox(
      controller: _postcodeController,
      labelText: "Post Code",
      hintText: "Enter code",
      isEditMode: widget.isEditMode,
      isRequired: true,
      errorText: _postcodeError,
      border: const BorderSide(width: 1, color: AppColors.cardBorder),
    );

    return Align(
      alignment: Alignment.centerLeft,
      child: Column(
        spacing: AppDimens.md,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CustomInputBox(
            controller: _nameController,
            labelText: "Certification / License Name",
            hintText: "Enter name",
            isRequired: true,
            isEditMode: widget.isEditMode,
            errorText: _nameError,
            border: const BorderSide(width: 1, color: AppColors.cardBorder),
          ),
          CustomInputBox(
            controller: _licenseNumberController,
            labelText: "License Number",
            hintText: "Enter number",
            isEditMode: widget.isEditMode,
            isRequired: true,
            errorText: _licenseError,
            border: const BorderSide(width: 1, color: AppColors.cardBorder),
          ),
          CustomComboBox(
            items: _licenseTypes
                .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                .toList(),
            border: const BorderSide(width: 1, color: AppColors.cardBorder),
            hintText: "Select type",
            labelText: "License Type",
            isRequired: true,
            selectedIndex: _licenseTypeIndex,
            errorText: _typeError,
            onChanged: (index) => setState(() => _licenseTypeIndex = index),
          ),

          // State & Postcode Layout
          if (isMobile) ...[
            stateDropdownWidget,
            postCodeInputWidget,
          ] else ...[
            Row(
              spacing: AppDimens.md,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 60, child: stateDropdownWidget),
                Expanded(flex: 40, child: postCodeInputWidget),
              ],
            ),
          ],

          // Action Buttons Section (Fixed width on desktop, stacked on mobile)
          if (isMobile)
            Column(spacing: AppDimens.md, children: actionButtons)
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              spacing: AppDimens.md,
              children: actionButtons,
            ),

          const Divider(),
        ],
      ),
    );
  }
}

class _BankAccountTabView extends ConsumerStatefulWidget {
  final Function(int)? goTab;
  const _BankAccountTabView({this.goTab});

  @override
  ConsumerState<_BankAccountTabView> createState() =>
      _BankAccountTabViewState();
}

class _BankAccountTabViewState extends ConsumerState<_BankAccountTabView> {
  final _bankNameController = TextEditingController();
  final _accountNumberController = TextEditingController();
  final _bsbController = TextEditingController();
  final _holderController = TextEditingController();

  final ScrollController _horizontalScrollController = ScrollController();

  bool _isEditMode = false;
  bool _isLoading = true;
  bool _hasWorkInfo = true;

  // 1. Silent processing state variable
  bool _isProcessing = false;

  // 2. Stored verification case reference
  VerificationCase? _verificationCase;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _horizontalScrollController.dispose();
    _bankNameController.dispose();
    _accountNumberController.dispose();
    _bsbController.dispose();
    _holderController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      final workInfo = await ref
          .read(accountSettingsProviderViewModelProvider.notifier)
          .getWorkInfo();

      if (!mounted) return;
      await ref.read(providerCompletenessViewModelProvider.notifier).refresh();

      if (workInfo == null) {
        setState(() {
          _hasWorkInfo = false;
          _isLoading = false;
        });
        return;
      }

      // Fetch explicit verification case to get the status flag
      final fetchedCase = await ref
          .read(verificationViewModelProvider.notifier)
          .getCase();
      if (mounted) {
        setState(() {
          _verificationCase = fetchedCase;
        });
      }

      final bankData = await ref
          .read(accountSettingsProviderViewModelProvider.notifier)
          .getBankDetail();

      if (mounted) {
        setState(() {
          _hasWorkInfo = true;
          if (bankData != null) {
            _bankNameController.text = bankData.bankName ?? "";
            _accountNumberController.text = bankData.accountNumber ?? "";
            _bsbController.text = bankData.bsbNumber ?? "";
            _holderController.text = bankData.accountHolderName ?? "";
            _isEditMode = true;
          }
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Failed to load details: $e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _submit() async {
    if (_isProcessing) return;

    if (_bankNameController.text.isEmpty ||
        _accountNumberController.text.isEmpty ||
        _bsbController.text.isEmpty ||
        _holderController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("All fields are required"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      setState(() => _isProcessing = true);

      final String successMessage;

      if (_isEditMode) {
        final response = await ref
            .read(accountSettingsProviderViewModelProvider.notifier)
            .updateBankDetail(
              request: PatchBankDetailsRequest(
                bankName: _bankNameController.text,
                accountNumber: _accountNumberController.text,
                bsbNumber: _bsbController.text,
                accountHolderName: _holderController.text,
              ),
            );

        successMessage =
            response!.message ?? "Bank detail updated successfully";
      } else {
        final response = await ref
            .read(accountSettingsProviderViewModelProvider.notifier)
            .createBankDetail(
              request: PostBankDetailsRequest(
                bankName: _bankNameController.text,
                accountNumber: _accountNumberController.text,
                bsbNumber: _bsbController.text,
                accountHolderName: _holderController.text,
              ),
            );

        successMessage =
            response!.message ?? "Bank detail created successfully";
      }

      if (mounted) {
        // Broadcast completeness state change locally
        ref.read(providerCompletenessViewModelProvider.notifier).refresh();

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(successMessage)));
        ref.read(providerCompletenessViewModelProvider.notifier).refresh();
        await _loadData();
      }
    } on DioException catch (e) {
      String message = e.response?.data['message'] ?? "Something went wrong";
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
      );
    } catch (error) {
      if (mounted) {
        String errorMessage = "Failed to save bank details.";

        if (error is DioException && error.response?.data != null) {
          final serverMessage = error.response!.data['message'] as String;
          errorMessage = serverMessage;
        } else {
          errorMessage = error.toString();
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMessage), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    final isMobileOrTablet = LayoutUtils.isMobileOrTablet(context);

    // Reactive subscription to provider profile completeness
    final completenessAsync = ref.watch(providerCompletenessViewModelProvider);

    // Compute Stripe unlock evaluation reactively inside build()
    final isStripeLocked = completenessAsync.when(
      data: (completenessData) {
        if (completenessData != null) {
          final isProfileDone = completenessData.profile == "completed";
          final isBankDone = completenessData.bankDetail == "completed";
          final isVerificationDone =
              completenessData.verification == "completed";
          final isCaseVerified = _verificationCase?.status == "approved";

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

    // Reusable Form content layout
    final bankFormContent = Column(
      spacing: AppDimens.md,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!_hasWorkInfo)
          Container(
            padding: const EdgeInsets.all(AppDimens.md),
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppDimens.radiusMd),
              border: Border.all(
                color: AppColors.warning.withValues(alpha: 0.3),
              ),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline, color: AppColors.warning),
                SizedBox(width: AppDimens.sm),
                Expanded(
                  child: Text(
                    "Work Information Required: Please complete your Work Info section before providing bank account details.",
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: AppDimens.fontMd,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        CustomInputBox(
          controller: _bankNameController,
          labelText: "Bank Name",
          hintText: "Enter bank name",
          isEditMode: _isEditMode,
          enabled: _hasWorkInfo,
          border: const BorderSide(width: 1, color: AppColors.cardBorder),
        ),
        CustomInputBox(
          controller: _holderController,
          labelText: "Account Holder Name",
          hintText: "Enter holder name",
          isEditMode: _isEditMode,
          enabled: _hasWorkInfo,
          border: const BorderSide(width: 1, color: AppColors.cardBorder),
        ),
        CustomInputBox(
          controller: _bsbController,
          labelText: "BSB Number",
          hintText: "Enter BSB",
          isEditMode: _isEditMode,
          enabled: _hasWorkInfo,
          border: const BorderSide(width: 1, color: AppColors.cardBorder),
        ),
        CustomInputBox(
          controller: _accountNumberController,
          labelText: "Account Number",
          hintText: "Enter account number",
          isEditMode: _isEditMode,
          enabled: _hasWorkInfo,
          border: const BorderSide(width: 1, color: AppColors.cardBorder),
        ),

        // ── FLEX / RESPONSIVE BUTTONS ROW ──
        Row(
          children: [
            if (isMobileOrTablet)
              Expanded(
                child: PrimaryButton(
                  height: 50,
                  label: _isEditMode ? "Update Details" : "Save Details",
                  isLoading: _isProcessing,
                  onPressed: _hasWorkInfo ? _submit : () {},
                ),
              )
            else
              IntrinsicWidth(
                child: PrimaryButton(
                  height: 50,
                  label: _isEditMode ? "Update Details" : "Save Details",
                  isLoading: _isProcessing,
                  onPressed: _hasWorkInfo ? _submit : () {},
                ),
              ),
          ],
        ),
      ],
    );

    // ── FLEX CONTROLLER VIEWPORT CONTAINER ──
    return LayoutBuilder(
      builder: (context, constraints) {
        final isStacked = isMobileOrTablet || constraints.maxWidth < 950;
        return SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppDimens.md),
            child: isStacked
                ? Column(
                    spacing: AppDimens.md,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FormBox(
                        title: "Bank Account Details",
                        child: bankFormContent,
                      ),
                      ConnectStripeView(isLocked: isStripeLocked),
                    ],
                  )
                : Row(
                    spacing: AppDimens.md,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Align(
                          alignment: Alignment.topLeft,
                          child: Container(
                            constraints: const BoxConstraints(maxWidth: 600),
                            child: FormBox(
                              title: "Bank Account Details",
                              child: bankFormContent,
                            ),
                          ),
                        ),
                      ),
                      ConnectStripeView(isLocked: isStripeLocked),
                    ],
                  ),
          ),
        );
      },
    );
  }
}

class _Tab extends StatelessWidget {
  final String title;

  const _Tab({required this.title});

  @override
  Widget build(BuildContext context) {
    return Tab(child: Text(title));
  }
}
