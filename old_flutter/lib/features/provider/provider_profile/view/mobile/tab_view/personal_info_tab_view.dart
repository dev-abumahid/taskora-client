import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/file_upload_helper.dart';
import 'package:service_marketplace_au_frontend/core/utils/functions.dart';
import 'package:service_marketplace_au_frontend/core/utils/validators.dart';
import 'package:service_marketplace_au_frontend/features/common/completeness/viewmodel/profile_provider_completeness_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/view/dialog/phone_otp_dialog.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/viewmodel/account_settings_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/create_profile/create_profile_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_suburb/get_suburb_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_suburb/get_suburb_response_data.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_state/get_state_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_state/get_state_response_data.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/patch_profile/patch_profile_request.dart';
import 'package:service_marketplace_au_frontend/features/storage/model/storage_folder.dart';
import 'package:service_marketplace_au_frontend/shared/providers/nav_profile_provider.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_paginated_searchable_dropdown.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/text_forms/calendar_text_form_field.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/text_forms/dropdown_text_form_field.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/text_forms/primary_text_form_field.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/phone_input_field.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/profile_pic.dart';

class PersonalInfoTabView extends ConsumerStatefulWidget {
  final VoidCallback? onSuccess;
  const PersonalInfoTabView({super.key, this.onSuccess});

  @override
  ConsumerState<PersonalInfoTabView> createState() =>
      _PersonalEditTabViewState();
}

class _PersonalEditTabViewState extends ConsumerState<PersonalInfoTabView> {
  final _formKey = GlobalKey<FormState>();
  final _lastNameController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _dobController = TextEditingController();
  final _countryController = TextEditingController();
  final _addressController = TextEditingController();
  final _postalController = TextEditingController();

  final _isLoading = ValueNotifier<bool>(true);
  final _isSaving = ValueNotifier<bool>(false);
  final _profileExists = ValueNotifier<bool>(false);
  final _avatarUrl = ValueNotifier<String?>(null);
  final _isUploadingAvatar = ValueNotifier<bool>(false);
  final _selectedDob = ValueNotifier<DateTime?>(null);

  // Track labels to provide to defaultLabel properties
  final _selectedStateLabel = ValueNotifier<String?>(null);
  final _selectedSuburbLabel = ValueNotifier<String?>(null);

  final _selectedStateId = ValueNotifier<String?>(null);
  final _selectedSuburbId = ValueNotifier<String?>(null);

  String _selectedCountryCode = '+61';

  final _states = ValueNotifier<List<GetStateResponseData>>([]);
  final _suburbs = ValueNotifier<List<GetSuburbResponseData>>([]);

  String? _phoneError;
  String? _stateError;
  String? _suburbError;

  bool? _isPhoneVerified;
  bool locked = false;

  void _parsePhoneNumber(String fullPhone) {
    const phoneCountryCodes = [
      '+61',
      '+1',
      '+44',
      '+64',
      '+91',
      '+49',
      '+33',
      '+81',
    ];
    for (final code in phoneCountryCodes) {
      if (fullPhone.startsWith(code)) {
        _selectedCountryCode = code;
        _phoneController.text = fullPhone.substring(code.length);
        return;
      }
    }
    _phoneController.text = fullPhone;
  }

  DateTime? getClampedDob(String dobText) {
    final parsed = dobText.isNotEmpty ? DateTime.tryParse(dobText) : null;
    if (parsed == null) return null;

    final minDate = DateTime(1900);
    final now = DateTime.now();
    // Ensure lastDate includes the entire current day up to 23:59:59
    final maxDate = DateTime(now.year, now.month, now.day, 23, 59, 59);

    if (parsed.isBefore(minDate)) return minDate;
    if (parsed.isAfter(maxDate)) return maxDate;

    return parsed;
  }

  Future<void> _loadInitialData() async {
    _isLoading.value = true;
    final response = await ref
        .read(accountSettingsViewModelProvider.notifier)
        .getProfile();
    if (response != null && mounted) {
      _profileExists.value = response.isProfileComplete();
      _firstNameController.text = response.data?.firstName ?? '';
      _lastNameController.text = response.data?.lastName ?? '';
      _emailController.text = response.data?.email ?? '';
      _parsePhoneNumber(response.data?.phone ?? '');
      _countryController.text = response.data?.country ?? '';
      _addressController.text = response.data?.streetAddress ?? '';
      _postalController.text = response.data?.postcode ?? '';
      _avatarUrl.value = response.data?.avatarUrl;
      _selectedStateLabel.value = response.data?.state;
      _selectedSuburbLabel.value = response.data?.suburb;
      locked = response.data?.locked ?? false;

      _isPhoneVerified = response.data?.phone != null
          ? response.data?.phoneVerified
          : null;

      if (response.data?.dateOfBirth != null) {
        final dob = getClampedDob(response.data!.dateOfBirth!);
        _selectedDob.value = dob;
        if (dob != null) {
          _dobController.text =
              "${dob.day.toString().padLeft(2, '0')}/${dob.month.toString().padLeft(2, '0')}/${dob.year}";
        }
      }
      await _loadStates(
        initialState: response.data!.state,
        initialSuburb: response.data!.suburb,
      );
    } else {
      await _loadStates();
    }
    _isLoading.value = false;
  }

  Future<void> _loadStates({
    String? initialState,
    String? initialSuburb,
  }) async {
    final response = await ref
        .read(accountSettingsViewModelProvider.notifier)
        .getStates(
          request: GetStateRequest(limit: AppConstants.defaultLimitSize),
        );
    if (response != null && response.data != null && mounted) {
      _states.value = response.data!.items;
      if (initialState != null) {
        final foundState = _states.value
            .where((s) => s.label == initialState)
            .firstOrNull;
        if (foundState != null) {
          _selectedStateId.value = foundState.value;
          _selectedStateLabel.value = foundState.label;
          await _loadSuburbs(foundState.value, initialSuburb: initialSuburb);
        }
      }
    }
  }

  Future<void> _loadSuburbs(String stateId, {String? initialSuburb}) async {
    final response = await ref
        .read(accountSettingsViewModelProvider.notifier)
        .getSuburbs(
          request: GetSuburbRequest(
            stateId: stateId,
            limit: AppConstants.defaultLimitSize,
          ),
        );
    if (response != null && response.data != null && mounted) {
      _suburbs.value = response.data!.items;
      if (initialSuburb != null) {
        final foundSuburb = _suburbs.value
            .where((c) => c.label == initialSuburb)
            .firstOrNull;
        if (foundSuburb != null) {
          _selectedSuburbId.value = foundSuburb.value;
          _selectedSuburbLabel.value = foundSuburb.label;
        }
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _dobController.dispose();
    _countryController.dispose();
    _addressController.dispose();
    _postalController.dispose();

    _isLoading.dispose();
    _isSaving.dispose();
    _profileExists.dispose();
    _avatarUrl.dispose();
    _isUploadingAvatar.dispose();
    _selectedDob.dispose();
    _selectedStateLabel.dispose();
    _selectedSuburbLabel.dispose();
    _selectedStateId.dispose();
    _selectedSuburbId.dispose();
    _states.dispose();
    _suburbs.dispose();
    super.dispose();
  }

  Future<void> _pickAndUploadAvatar() async {
    _isUploadingAvatar.value = true;
    try {
      final uploaded = await FileUploadHelper().pickAndUploadSingleFile(
        folder: StorageFolder.profile,
        type: FileType.image,
      );
      if (uploaded == null) return;
      if (!mounted) return;
      _avatarUrl.value = uploaded.blobUrl;
      await ref
          .read(accountSettingsViewModelProvider.notifier)
          .updateProfile(
            request: PatchProfileRequest(avatarUrl: uploaded.blobUrl),
          );
      ref.invalidate(navProfileProvider);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Profile photo updated.')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Upload error: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      _isUploadingAvatar.value = false;
    }
  }

  Future<void> _submit() async {
    final isFormValid = _formKey.currentState?.validate() ?? false;
    setState(() {
      _phoneError = Validators.phoneDigits(_phoneController.text.trim());

      if (_selectedStateLabel.value == null ||
          _selectedStateLabel.value!.trim().isEmpty) {
        _stateError = 'State is required';
      } else {
        _stateError = null;
      }

      if (_selectedSuburbLabel.value == null ||
          _selectedSuburbLabel.value!.trim().isEmpty) {
        _suburbError = 'Suburb is required';
      } else {
        _suburbError = null;
      }
    });

    if (!isFormValid ||
        _phoneError != null ||
        _stateError != null ||
        _suburbError != null) {
      return;
    }

    _isSaving.value = true;
    final dobString = _selectedDob.value?.toIso8601String().split('T')[0];

    try {
      if (_profileExists.value) {
        final request = PatchProfileRequest(
          firstName: _firstNameController.text,
          lastName: _lastNameController.text,
          phone: _selectedCountryCode + _phoneController.text,
          country: _countryController.text,
          streetAddress: _addressController.text,
          state: _selectedStateLabel.value,
          suburb: _selectedSuburbLabel.value,
          postcode: _postalController.text,
          dateOfBirth: dobString,
        );

        final result = await ref
            .read(accountSettingsViewModelProvider.notifier)
            .updateProfile(request: request);

        if (mounted) {
          final message = result?.message ?? "Profile updated successfully";
          widget.onSuccess?.call();
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(message)));
        }
      } else {
        final request = CreateProfileRequest(
          firstName: _firstNameController.text,
          lastName: _lastNameController.text,
          phone: _selectedCountryCode + _phoneController.text,
          country: _countryController.text,
          streetAddress: _addressController.text,
          state: _selectedStateLabel.value ?? '',
          suburb: _selectedSuburbLabel.value ?? '',
          postcode: _postalController.text,
          avatarUrl: _avatarUrl.value,
          dateOfBirth: dobString ?? '',
        );

        final response = await ref
            .read(accountSettingsViewModelProvider.notifier)
            .createProfile(request: request);

        if (mounted) {
          if (response?.success == true) {
            final message = response?.message ?? "Profile created successfully";
            widget.onSuccess?.call();
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(message)));
            await _loadInitialData();
          } else if (response?.message != null) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(response!.message!)));
          }
        }
      }
    } on DioException catch (e) {
      if (mounted) {
        final message = e.response?.data['message'] ?? 'Something went wrong';
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message!)));
      }
    } finally {
      _isSaving.value = false;
    }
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
                // Profile Photo Section
                Column(
                  children: [
                    ValueListenableBuilder<String?>(
                      valueListenable: _avatarUrl,
                      builder: (context, url, _) {
                        return ValueListenableBuilder<bool>(
                          valueListenable: _isUploadingAvatar,
                          builder: (context, uploading, _) {
                            return GestureDetector(
                              onTap: uploading ? null : _pickAndUploadAvatar,
                              child: Stack(
                                children: [
                                  ProfilePic(
                                    imageUrl: url ?? "",
                                    placeholder: _firstNameController.text,
                                    imageCircular: true,
                                    width: 100,
                                    height: 100,
                                  ),
                                  if (uploading)
                                    const Positioned.fill(
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          color: Colors.black38,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Center(
                                          child: SizedBox(
                                            width: 24,
                                            height: 24,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ),
                                    )
                                  else
                                    Positioned(
                                      bottom: 0,
                                      right: 0,
                                      child: Container(
                                        padding: const EdgeInsets.all(
                                          AppDimens.xs,
                                        ),
                                        decoration: const BoxDecoration(
                                          color: AppColors.primary,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.camera_alt_outlined,
                                          color: Colors.white,
                                          size: AppDimens.iconSm,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                    ),
                    const SizedBox(height: AppDimens.sm),
                    const Text(
                      "Company Logo / Profile Photo",
                      style: TextStyle(
                        fontSize: AppDimens.fontMd,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Text(
                      "JPG, PNG or GIF, Max 2MB.",
                      style: TextStyle(
                        fontSize: AppDimens.fontSm,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),

                // Fields
                PrimaryTextFormField(
                  controller: _firstNameController,
                  label: "First Name",
                  hint: "Enter First Name",
                  enable: !locked,
                  validator: (val) => Validators.name(val, 'First name'),
                ),
                PrimaryTextFormField(
                  controller: _lastNameController,
                  label: "Last Name",
                  hint: "Enter Last Name",
                  enable: !locked,
                  validator: (val) => Validators.name(val, 'Last name'),
                ),
                PrimaryTextFormField(
                  controller: _emailController,
                  label: "Email",
                  enable: false,
                  hint: "Enter Email",
                  suffixIcon: _emailController.text.trim().isNotEmpty
                      ? const Icon(Icons.lock_outline, size: AppDimens.iconSm)
                      : null,
                ),
                PhoneInputField(
                  selectedCode: _selectedCountryCode,
                  onCodeChanged: (code) =>
                      setState(() => _selectedCountryCode = code),
                  controller: _phoneController,
                  errorText: _phoneError,
                  onChanged: (val) => setState(() {
                    if (val.length > 9) {
                      _phoneError = "Phone number can not exceed 9 digits";
                    } else {
                      _phoneError = null;
                    }
                  }),
                  isVerified: _isPhoneVerified,
                  onVerification: () async {
                    await showVerifyOtpDialog(context);
                    await ref
                        .read(providerCompletenessViewModelProvider.notifier)
                        .refresh();
                    await _loadInitialData();
                  },
                  isRequired: true,
                  labelStyle: const TextStyle(
                    fontSize: AppDimens.fontLg,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                CalendarTextFormField(
                  controller: _dobController,
                  label: "Date of Birth",
                  isRequired: true,
                  firstDate: DateTime(1900),
                  lastDate: subtractYears(
                    DateTime.now(),
                    AppConstants.defaultLegalAgeYear,
                  ),
                  enable: !locked,
                  hint: "DD-MM-YYYY",
                  onDateSelected: (val) => _selectedDob.value = val,
                  validator: (val) => Validators.required(val, 'Date of birth'),
                ),
                DropdownTextFormField<String>(
                  items: const [
                    DropdownMenuItem(value: "AU", child: Text("Australia")),
                  ],
                  label: "Country",
                  hint: "Select Country",
                  isRequired: true,
                  value: _countryController.text.isNotEmpty
                      ? _countryController.text
                      : null,
                  onChanged: (val) => _countryController.text = val ?? "AU",
                  validator: (val) => Validators.required(val, 'Country'),
                ),
                PrimaryTextFormField(
                  controller: _addressController,
                  label: "Street address",
                  isRequired: true,
                  hint: "Enter Street address",
                  validator: (val) =>
                      Validators.required(val, 'Street address'),
                ),

                // State Paginated Dropdown Field
                ValueListenableBuilder<String?>(
                  valueListenable: _selectedStateLabel,
                  builder: (context, stateLabel, _) {
                    return CustomPaginatedSearchableDropdown<
                      GetStateResponseData
                    >(
                      labelText: "State",
                      labelTextSize: AppDimens.fontLg,
                      labelWeight: FontWeight.w600,
                      labelTextColor: AppColors.textPrimary,
                      hintText: "Search and select state...",
                      isRequired: true,
                      defaultLabel: stateLabel,
                      itemLabel: (stateItem) => stateItem.label,
                      border: BorderSide(width: 1, color: AppColors.cardBorder),
                      padding: EdgeInsetsGeometry.symmetric(
                        horizontal: AppDimens.md,
                        vertical: AppDimens.smMd,
                      ),
                      foregroundColor: Colors.black,
                      fontSize: AppDimens.fontMd,
                      onSearch: (query, page, limit) async {
                        final response = await ref
                            .read(accountSettingsViewModelProvider.notifier)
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

                        // Reset suburb selections perfectly
                        _selectedSuburbId.value = null;
                        _selectedSuburbLabel.value = null;
                        _suburbs.value = [];

                        _loadSuburbs(selectedState.value);
                      },
                    );
                  },
                ),
                // Suburb Paginated Dropdown Field
                ValueListenableBuilder<String?>(
                  valueListenable: _selectedStateLabel,
                  builder: (context, stateLabel, _) {
                    return ValueListenableBuilder<String?>(
                      valueListenable: _selectedSuburbLabel,
                      builder: (context, suburbLabel, _) {
                        return CustomPaginatedSearchableDropdown<
                          GetSuburbResponseData
                        >(
                          key: ValueKey('suburb_paginated_field_${stateLabel}'),
                          labelText: "Suburb",
                          hintText: "Search and select suburb...",
                          isRequired: true,
                          enabled: stateLabel != null,
                          defaultLabel: suburbLabel,
                          labelTextSize: AppDimens.fontLg,
                          labelWeight: FontWeight.w600,
                          labelTextColor: AppColors.textPrimary,
                          itemLabel: (suburbItem) => suburbItem.label,
                          errorText: _suburbError,
                          padding: EdgeInsetsGeometry.symmetric(
                            horizontal: AppDimens.md,
                            vertical: AppDimens.smMd,
                          ),
                          fontSize: AppDimens.fontMd,
                          border: BorderSide(
                            width: 1,
                            color: AppColors.cardBorder,
                          ),
                          onSearch: (query, page, limit) async {
                            if (_selectedStateId.value == null) return [];

                            final response = await ref
                                .read(accountSettingsViewModelProvider.notifier)
                                .getSuburbs(
                                  request: GetSuburbRequest(
                                    stateId: _selectedStateId.value!,
                                    search: query,
                                    page: page,
                                    limit: limit,
                                  ),
                                );
                            final list = response?.data?.items ?? [];
                            _suburbs.value = list;
                            return list;
                          },
                          onItemSelected: (selectedSuburb) {
                            _selectedSuburbId.value = selectedSuburb.value;
                            _selectedSuburbLabel.value = selectedSuburb.label;

                            setState(() {
                              _suburbError = null;
                            });

                            // Autofill the postal code immediately
                            if (selectedSuburb.postalcode != null &&
                                selectedSuburb.postalcode!.isNotEmpty) {
                              _postalController.text =
                                  selectedSuburb.postalcode!;
                            }
                          },
                        );
                      },
                    );
                  },
                ),

                PrimaryTextFormField(
                  controller: _postalController,
                  label: "Postal code",
                  isRequired: true,
                  hint: "Enter Postal",
                  validator: (val) => Validators.required(val, 'Postal code'),
                ),

                const SizedBox(height: AppDimens.md),
                ValueListenableBuilder<bool>(
                  valueListenable: _isSaving,
                  builder: (context, saving, _) {
                    return PrimaryButton(
                      label: "Save",
                      isLoading: saving,
                      onPressed: _submit,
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
