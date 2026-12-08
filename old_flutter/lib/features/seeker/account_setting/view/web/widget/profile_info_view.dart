import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/file_upload_helper.dart';
import 'package:service_marketplace_au_frontend/core/utils/functions.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/core/utils/validators.dart';
import 'package:service_marketplace_au_frontend/features/common/completeness/viewmodel/profile_provider_completeness_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/create_profile/create_profile_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_profile/get_profile_response.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_state/get_state_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_state/get_state_response_data.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_suburb/get_suburb_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_suburb/get_suburb_response_data.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/patch_profile/patch_profile_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/view/dialog/phone_otp_dialog.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/view/web/account_setting_page.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/view/web/widget/form_box.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/viewmodel/account_settings_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/storage/model/storage_folder.dart';
import 'package:service_marketplace_au_frontend/shared/providers/nav_profile_provider.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_calendar_box.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_combo_box.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_input_box.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_paginated_searchable_dropdown.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/phone_input_field.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/profile_pic.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileInfoView extends ConsumerStatefulWidget {
  final bool isProvider;
  const ProfileInfoView({super.key, required this.isProvider});

  @override
  ConsumerState<ProfileInfoView> createState() => _ProfileInfoViewState();
}

class _ProfileInfoViewState extends ConsumerState<ProfileInfoView> {
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _countryController = TextEditingController();
  final _addressController = TextEditingController();
  final _postalController = TextEditingController();
  String dobText = "";

  List<GetStateResponseData> _states = [];
  List<GetSuburbResponseData> _suburbs = [];

  String? _avatarUrl;
  bool _isUploadingAvatar = false;

  int _countryIndex = -1;
  final List<String> _countries = ["AU"];

  String _selectedCountryCode = '+61';

  String? _selectedStateLabel;
  String? _selectedStateId;

  String? _selectedSuburbLabel;

  bool _profileExists = false;
  String? _firstNameError;
  String? _emailError;
  String? _phoneError;
  String? _countryError;
  String? _addressError;
  String? _postalError;
  String? _stateError;
  String? _suburbError;
  String? _dobError;

  bool _isPageLoading = true;
  bool _isSaving = false;
  bool _isStatesLoading = false;
  String? _statesFetchError;
  bool _isSuburbLoading = false;
  String? _suburbFetchError;

  bool? _isPhoneVerified;
  bool locked = false;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
    _loadStates();
  }

  Future<void> _loadProfileData() async {
    final response = await ref
        .read(accountSettingsViewModelProvider.notifier)
        .getProfile();

    final data = (response ?? GetProfileResponse()).data;
    final profileExists = response?.isProfileComplete();

    if (!mounted) return;

    setState(() {
      _profileExists = profileExists ?? false;
      _firstNameController.text = data?.firstName ?? '';
      _lastNameController.text = data?.lastName ?? '';
      _emailController.text =
          Supabase.instance.client.auth.currentUser?.email ?? "";

      _parsePhoneNumber(data?.phone ?? '');

      _countryIndex = data?.country == 'AU' ? 0 : -1;
      _countryController.text = data?.country ?? '';
      _addressController.text = data?.streetAddress ?? '';
      _postalController.text = data?.postcode ?? '';
      dobText = data?.dateOfBirth ?? '';
      _avatarUrl = data?.avatarUrl;

      _selectedStateLabel = data?.state;
      _selectedSuburbLabel = data?.suburb;

      _loadStates(initialState: data?.state, initialSuburb: data?.suburb);
      _isPageLoading = (response == null);
      _isPhoneVerified = data?.phone != null ? data?.phoneVerified : null;
      locked = data?.locked ?? false;
      print("DS $locked");
    });
  }

  Future<void> _loadStates({
    String? initialState,
    String? initialSuburb,
  }) async {
    setState(() {
      _isStatesLoading = true;
      _statesFetchError = null;
    });
    try {
      final response = await ref
          .read(accountSettingsViewModelProvider.notifier)
          .getStates(
            request: GetStateRequest(limit: AppConstants.defaultLimitSize),
          );
      if (mounted) {
        if (response != null && response.data != null) {
          setState(() {
            _states = response.data!.items;
            if (initialState != null) {
              final matchedState = _states.firstWhere(
                (s) => s.label == initialState,
                orElse: () => _states.first,
              );
              // CRITICAL FIX: Set the state ID here so onSearch can access it after refresh
              _selectedStateId = matchedState.value;
              _selectedStateLabel = matchedState.label;

              _loadSuburbs(matchedState.value, initialSuburb: initialSuburb);
            }
          });
        } else {
          setState(() => _statesFetchError = "Failed to load states");
        }
      }
    } catch (e) {
      if (mounted) setState(() => _statesFetchError = "Error loading states");
    } finally {
      if (mounted) setState(() => _isStatesLoading = false);
    }
  }

  Future<void> _loadSuburbs(String stateId, {String? initialSuburb}) async {
    setState(() {
      _isSuburbLoading = true;
      _suburbFetchError = null;
    });
    try {
      final response = await ref
          .read(accountSettingsViewModelProvider.notifier)
          .getSuburbs(
            request: GetSuburbRequest(
              stateId: stateId,
              limit: AppConstants.defaultLimitSize,
            ),
          );

      if (mounted) {
        if (response != null && response.data != null) {
          setState(() {
            _suburbs = response.data!.items;
            if (initialSuburb != null) {
              _selectedSuburbLabel = initialSuburb;
            }
          });
        } else {
          setState(() => _suburbFetchError = "Failed to load suburbs");
        }
      }
    } catch (e) {
      if (mounted) setState(() => _suburbFetchError = "Error loading Suburbs");
    } finally {
      if (mounted) setState(() => _isSuburbLoading = false);
    }
  }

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

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _countryController.dispose();
    _addressController.dispose();
    _postalController.dispose();
    super.dispose();
  }

  Future<void> _pickAndUploadAvatar() async {
    setState(() => _isUploadingAvatar = true);
    try {
      final uploaded = await FileUploadHelper().pickAndUploadSingleFile(
        folder: StorageFolder.profile,
        type: FileType.image,
      );
      if (uploaded == null) return;

      if (!mounted) return;
      setState(() => _avatarUrl = uploaded.blobUrl);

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
      if (mounted) setState(() => _isUploadingAvatar = false);
    }
  }

  DateTime? getClampedDob(String dobText) {
    final parsed = dobText.isNotEmpty ? DateTime.tryParse(dobText) : null;
    if (parsed == null) return null;

    final minDate = DateTime(1900);
    // Ensure lastDate includes the entire current day up to 23:59:59
    final maxDate = subtractYears(
      DateTime.now(),
      AppConstants.defaultLegalAgeYear,
    );

    if (parsed.isAfter(maxDate) || parsed.isBefore(minDate)) {
      _dobError =
          "Invalid Date of Birth ${parsed.day}/${parsed.month}/${parsed.year} detected. Please set a valid date.";
    } else {
      _dobError = null;
    }

    if (parsed.isBefore(minDate)) return minDate;
    if (parsed.isAfter(maxDate)) return maxDate;

    return parsed;
  }

  Future<void> _validateForm() async {
    setState(() {
      _firstNameError = _firstNameController.text.isEmpty
          ? "First name is required"
          : null;

      if (_emailController.text.isEmpty) {
        _emailError = "Email is required";
      } else if (!_emailController.text.contains('@')) {
        _emailError = "Enter a valid email address";
      } else {
        _emailError = null;
      }

      _phoneError = Validators.phoneDigits(_phoneController.text);
      _countryError = _countryIndex == -1 ? "Country is required" : null;
      _addressError = _addressController.text.isEmpty
          ? "Street address is required"
          : null;
      _postalError = _postalController.text.isEmpty
          ? "Postal code is required"
          : null;
      _dobError = dobText.isEmpty ? "Date of birth is required" : null;
      _stateError = _selectedStateLabel == null
          ? "Please select a state"
          : null;
      _suburbError = _selectedSuburbLabel == null
          ? "Please select a suburb"
          : null;
    });

    if (_firstNameError == null &&
        _emailError == null &&
        _phoneError == null &&
        _countryError == null &&
        _addressError == null &&
        _postalError == null &&
        _stateError == null &&
        _suburbError == null &&
        _dobError == null) {
      setState(() => _isSaving = true);
      try {
        if (_profileExists) {
          final request = PatchProfileRequest(
            firstName: _firstNameController.text,
            lastName: _lastNameController.text,
            phone: _selectedCountryCode + _phoneController.text,
            country: _countryIndex != -1 ? _countries[_countryIndex] : null,
            streetAddress: _addressController.text,
            state: _selectedStateLabel,
            suburb: _selectedSuburbLabel,
            postcode: _postalController.text,
            dateOfBirth: dobText,
          );

          final response = await ref
              .read(accountSettingsViewModelProvider.notifier)
              .updateProfile(request: request);

          if (mounted && response != null && response.success == true) {
            ref.read(providerCompletenessViewModelProvider.notifier).refresh();

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  response.message ?? "Profile created successfully",
                ),
              ),
            );
            ref.invalidate(navProfileProvider);
            await _loadProfileData();
          }
        } else {
          final request = CreateProfileRequest(
            firstName: _firstNameController.text,
            lastName: _lastNameController.text,
            phone: _selectedCountryCode + _phoneController.text,
            country: _countryIndex != -1 ? _countries[_countryIndex] : '',
            streetAddress: _addressController.text,
            state: _selectedStateLabel ?? "",
            suburb: _selectedSuburbLabel ?? "",
            postcode: _postalController.text,
            avatarUrl: _avatarUrl,
            dateOfBirth: dobText,
          );

          final response = await ref
              .read(accountSettingsViewModelProvider.notifier)
              .createProfile(request: request);

          if (mounted && response != null && response.success == true) {
            ref.read(providerCompletenessViewModelProvider.notifier).refresh();

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(response.message ?? "Profile saved successfully"),
              ),
            );

            setState(() {
              _profileExists = true;
            });

            ref.invalidate(navProfileProvider);
            await _loadProfileData();
          }
        }
      } on DioException catch (e) {
        String message = e.response?.data['message'] ?? "Something went wrong";
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
        );
      } catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Operation failed: $error"),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      } finally {
        if (mounted) setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isPageLoading) return const Center(child: CircularProgressIndicator());

    return FormBox(
      title: "Profile Info",
      child: Column(
        spacing: AppDimens.smMd,
        children: [
          Flex(
            direction: (LayoutUtils.isMobileOrTablet(context))
                ? Axis.vertical
                : Axis.horizontal,
            mainAxisAlignment: (LayoutUtils.isMobileOrTablet(context))
                ? MainAxisAlignment.center
                : MainAxisAlignment.start,
            spacing: AppDimens.sm,
            children: [
              GestureDetector(
                onTap: _isUploadingAvatar ? null : _pickAndUploadAvatar,
                child: Stack(
                  children: [
                    ProfilePic(
                      imageUrl: _avatarUrl ?? "",
                      placeholder: _firstNameController.text,
                      imageCircular: true,
                    ),
                    if (_isUploadingAvatar)
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: Colors.black38,
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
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
                          padding: const EdgeInsets.all(AppDimens.xs),
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.camera_alt_outlined,
                            color: Colors.white,
                            size: AppDimens.iconSm,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: (LayoutUtils.isMobileOrTablet(context))
                    ? CrossAxisAlignment.center
                    : CrossAxisAlignment.start,
                spacing: AppDimens.sm,
                children: [
                  Text(
                    "Profile Photo",
                    style: TextStyle(
                      fontSize: AppDimens.fontMdLg,
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    "JPG, PNG or GIF, Max 2MB.",
                    style: TextStyle(
                      fontSize: AppDimens.fontSmMd,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Flex(
            direction: (LayoutUtils.isMobileOrTablet(context))
                ? Axis.vertical
                : Axis.horizontal,
            spacing: AppDimens.smMd,
            children: [
              buildInput(
                context,
                child: CustomInputBox(
                  controller: _firstNameController,
                  labelText: "First Name",
                  hintText: "Enter first name",
                  enabled: !locked,
                  errorText: _firstNameError,
                  onChanged: (val) => setState(() => _firstNameError = null),
                  border: BorderSide(width: 1, color: AppColors.cardBorder),
                ),
              ),
              buildInput(
                context,
                child: CustomInputBox(
                  controller: _lastNameController,
                  labelText: "Last Name",
                  hintText: "Enter last name",
                  enabled: !locked,
                  border: BorderSide(width: 1, color: AppColors.cardBorder),
                ),
              ),
            ],
          ),
          CustomInputBox(
            controller: _emailController,
            labelText: "Email",
            errorText: _emailError,
            isRequired: true,
            hintText: "Enter Email",
            postIconPath: _emailController.text.isNotEmpty
                ? Icons.lock_outline
                : null,
            enabled: _emailController.text.isEmpty,
            border: BorderSide(width: 1, color: AppColors.cardBorder),
          ),
          Flex(
            direction: (LayoutUtils.isMobileOrTablet(context))
                ? Axis.vertical
                : Axis.horizontal,
            spacing: AppDimens.smMd,
            children: [
              buildInput(
                context,
                child: PhoneInputField(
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
                    await _loadProfileData();
                  },
                ),
              ),
              buildInput(
                context,
                child: CustomComboBox(
                  items: const [
                    DropdownMenuItem(value: "AU", child: Text("Australia")),
                  ],
                  selectedIndex: _countryIndex,
                  onChanged: (index) => setState(() {
                    _countryIndex = index;
                    _countryError = null;
                    _countryController.text = _countries[index];
                  }),
                  labelText: "Country",
                  isRequired: true,
                  hintText: "Select Country",
                  errorText: _countryError,
                  border: BorderSide(width: 1, color: AppColors.cardBorder),
                ),
              ),
            ],
          ),
          Flex(
            direction: (LayoutUtils.isMobileOrTablet(context))
                ? Axis.vertical
                : Axis.horizontal,
            spacing: AppDimens.smMd,
            children: [
              buildInput(
                context,
                child: CustomInputBox(
                  controller: _addressController,
                  labelText: "Street address",
                  hintText: "Enter Street address",
                  isRequired: true,
                  errorText: _addressError,
                  onChanged: (val) => setState(() => _addressError = null),
                  border: BorderSide(width: 1, color: AppColors.cardBorder),
                ),
              ),
              buildInput(
                context,
                child: CustomPaginatedSearchableDropdown<GetStateResponseData>(
                  labelText: "State",
                  hintText: "Search and select state...",
                  isRequired: true,
                  enabled: !_isStatesLoading,
                  border: const BorderSide(
                    width: 1,
                    color: AppColors.cardBorder,
                  ),
                  defaultLabel: _selectedStateLabel,
                  errorText: _statesFetchError ?? _stateError,
                  itemLabel: (stateItem) => stateItem.label,
                  onSearch: (query, page, limit) async {
                    final response = await ref
                        .read(accountSettingsViewModelProvider.notifier)
                        .getStates(
                          request: GetStateRequest(
                            search: query.trim().isEmpty ? null : query.trim(),
                            page: page,
                            limit: limit,
                          ),
                        );
                    return response?.data?.items ?? [];
                  },
                  onItemSelected: (selectedState) {
                    setState(() {
                      _selectedStateId = selectedState.value;
                      _selectedStateLabel = selectedState.label;
                      _stateError = null;

                      _selectedSuburbLabel = null;
                      _suburbError = null;
                      _suburbFetchError = null;
                      _suburbs = [];

                      _loadSuburbs(selectedState.value);
                    });
                  },
                ),
              ),
            ],
          ),
          Flex(
            direction: (LayoutUtils.isMobileOrTablet(context))
                ? Axis.vertical
                : Axis.horizontal,
            spacing: AppDimens.smMd,
            children: [
              buildInput(
                context,
                child: CustomPaginatedSearchableDropdown<GetSuburbResponseData>(
                  labelText: "Suburb",
                  hintText: _isSuburbLoading ? "Loading..." : "Select suburb",
                  isRequired: true,
                  defaultLabel: _selectedSuburbLabel,
                  enabled: _selectedStateLabel != null && !_isSuburbLoading,
                  border: const BorderSide(
                    width: 1,
                    color: AppColors.cardBorder,
                  ),
                  errorText: _suburbFetchError ?? _suburbError,
                  itemLabel: (suburbItem) => suburbItem.label,
                  onSearch: (query, page, limit) async {
                    if (_selectedStateId == null) return [];

                    final response = await ref
                        .read(accountSettingsViewModelProvider.notifier)
                        .getSuburbs(
                          request: GetSuburbRequest(
                            stateId: _selectedStateId!,
                            search: query.trim().isEmpty ? null : query.trim(),
                            page: page,
                            limit: limit,
                          ),
                        );
                    return response?.data?.items ?? [];
                  },
                  onItemSelected: (selectedSuburb) {
                    setState(() {
                      _selectedSuburbLabel = selectedSuburb.label;
                      _suburbError = null;

                      if (selectedSuburb.postalcode != null &&
                          selectedSuburb.postalcode!.isNotEmpty) {
                        _postalController.text = selectedSuburb.postalcode!;
                        _postalError = null;
                      }
                    });
                  },
                ),
              ),
              buildInput(
                context,
                child: CustomInputBox(
                  controller: _postalController,
                  hintText: "Enter Postal",
                  labelText: "Postal Code",
                  isRequired: true,
                  errorText: _postalError,
                  onChanged: (val) => setState(() => _postalError = null),
                  border: BorderSide(width: 1, color: AppColors.cardBorder),
                ),
              ),
            ],
          ),
          Flex(
            direction: (LayoutUtils.isMobileOrTablet(context))
                ? Axis.vertical
                : Axis.horizontal,
            spacing: AppDimens.smMd,
            children: [
              buildInput(
                context,
                child: CustomCalendarBox(
                  label: "Date of Birth",
                  hintText: "Select date",
                  isRequired: true,
                  firstDate: DateTime(1900),
                  enabled: !locked,
                  lastDate: subtractYears(
                    DateTime.now(),
                    AppConstants.defaultLegalAgeYear,
                  ),
                  value: dobText.isNotEmpty ? getClampedDob(dobText) : null,
                  errorText: _dobError,
                  onChanged: (DateTime? val) {
                    if (val != null) {
                      setState(() {
                        dobText = val.toIso8601String().split('T')[0];
                        _dobError = null;
                      });
                    }
                  },
                  border: BorderSide(width: 1, color: AppColors.cardBorder),
                ),
              ),
            ],
          ),
          SizedBox(height: AppDimens.sm),
          Align(
            alignment: Alignment.centerLeft,
            child: PrimaryButton(
              width: (LayoutUtils.isMobile(context)) ? double.infinity : 200,
              height: 50,
              label: "Save Changes",
              isLoading: _isSaving,
              onPressed: _isSaving ? () {} : _validateForm,
            ),
          ),
        ],
      ),
    );
  }
}
