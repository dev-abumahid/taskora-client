import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/core/utils/functions.dart';
import 'package:service_marketplace_au_frontend/features/common/completeness/viewmodel/profile_provider_completeness_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/view/dialog/phone_otp_dialog.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/providers/nav_profile_provider.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_paginated_searchable_dropdown.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/phone_input_field.dart';

import '../../../../../../app/theme/app_colors.dart';
import '../../../../../../app/theme/app_dimens.dart';
import '../../../../../../core/utils/file_upload_helper.dart';
import '../../../../../../core/utils/validators.dart';
import '../../../../../../shared/constants/dropdown_data.dart';
import '../../../../../../shared/widgets/custom_combo_box.dart';
import '../../../../../../shared/widgets/custom_text_field.dart';
import '../../../../../../shared/widgets/primary_button.dart';
import '../../../../../../shared/widgets/profile_pic.dart';
import '../../../../../storage/model/storage_folder.dart';
import '../../../../service/create_service/view/mobile/create_service_screen.dart';
import '../../../model/create_profile/create_profile_request.dart';
import '../../../model/get_profile/get_profile_response_data.dart';
import '../../../model/get_state/get_state_request.dart';
import '../../../model/get_state/get_state_response_data.dart';
import '../../../model/get_suburb/get_suburb_request.dart';
import '../../../model/get_suburb/get_suburb_response_data.dart';
import '../../../model/patch_profile/patch_profile_request.dart';
import '../../../viewmodel/account_settings_viewmodel.dart';

class ProfileSettingsScreen extends ConsumerStatefulWidget {
  const ProfileSettingsScreen({super.key});

  @override
  ConsumerState<ProfileSettingsScreen> createState() =>
      _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends ConsumerState<ProfileSettingsScreen> {
  bool _isLoading = false;
  bool _isSaving = false;
  bool _isProfileExist = false;
  bool _isUploadingAvatar = false;
  bool? _isPhoneVerified;
  String _avatarUrl = '';

  final _formKey = GlobalKey<FormState>();
  final _fNameCtrl = TextEditingController();
  final _lNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _postCodeCtrl = TextEditingController();

  String? _selectedCountryErr;
  int _selectedCountryIndex = 0;

  String _selectedCountryCode = '+61';
  String? _phoneError;

  bool _isLoadingState = false;
  List<GetStateResponseData> _states = [];
  String? _selectedStateId;
  String? _selectedStateLabel;
  String? _selectedStateErr;

  bool _isLoadingSuburb = false;
  List<GetSuburbResponseData> _suburbs = [];
  String? _selectedSuburbId;
  String? _selectedSuburbLabel;
  String? _selectedSuburbErr;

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
        _phoneCtrl.text = fullPhone.substring(code.length);
        return;
      }
    }
    _phoneCtrl.text = fullPhone;
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _fetchProfile();
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsetsGeometry.symmetric(horizontal: 16, vertical: 20),
        child: _isLoading
            ? Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_isProfileExist) _buildProfilePhoto(),
                    SizedBox(height: 20),
                    Form(
                      key: _formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ── First Name ────────────────────────────────────────
                          FieldLabel(label: 'First Name', isRequired: true),
                          const SizedBox(height: AppDimens.smMd),
                          CustomTextField(
                            controller: _fNameCtrl,
                            hint: 'Enter first name',
                            keyboardType: TextInputType.name,
                            validator: (v) => Validators.name(v, 'First name'),
                          ),
                          const SizedBox(height: AppDimens.md),

                          // ── Last Name ────────────────────────────────────────
                          FieldLabel(label: 'Last Name', isRequired: true),
                          const SizedBox(height: AppDimens.smMd),
                          CustomTextField(
                            controller: _lNameCtrl,
                            hint: 'Enter last name',
                            keyboardType: TextInputType.name,
                            validator: (v) => Validators.name(v, 'Last name'),
                          ),
                          const SizedBox(height: AppDimens.md),

                          // ── Email ────────────────────────────────────────
                          FieldLabel(label: 'Email', isRequired: true),
                          const SizedBox(height: AppDimens.smMd),
                          CustomTextField(
                            controller: _emailCtrl,
                            hint: 'Enter Email',
                            keyboardType: TextInputType.emailAddress,
                            validator: (v) => Validators.email(v),
                            readOnly: true,
                            enabled: false,
                          ),
                          const SizedBox(height: AppDimens.md),

                          // ── Phone ────────────────────────────────────────
                          PhoneInputField(
                            selectedCode: _selectedCountryCode,
                            onCodeChanged: (code) =>
                                setState(() => _selectedCountryCode = code),
                            controller: _phoneCtrl,
                            errorText: _phoneError,
                            onVerification: () async {
                              await showVerifyOtpDialog(context);
                              await ref
                                  .read(
                                    providerCompletenessViewModelProvider
                                        .notifier,
                                  )
                                  .refresh();
                              await _fetchProfile();
                            },
                            onChanged: (val) => setState(() {
                              if (val.length > 9) {
                                _phoneError =
                                    "Phone number can not exceed 9 digits";
                              } else {
                                _phoneError = null;
                              }
                            }),
                            isVerified: _isPhoneVerified,
                            isRequired: true,
                            labelStyle: const TextStyle(
                              fontSize: AppDimens.fontMd,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: AppDimens.md),

                          FieldLabel(label: 'Date of Birth', isRequired: true),
                          const SizedBox(height: AppDimens.smMd),
                          CustomTextField(
                            controller: _dobCtrl,
                            hint: 'Date of birth',
                            keyboardType: TextInputType.datetime,
                            readOnly: true,
                            suffixIcon: Icon(Icons.calendar_month_outlined),
                            onTap: () async {
                              final picked = await _showDatePicker(context);
                              if (picked != null) {
                                final date = picked.toIso8601String().substring(
                                  0,
                                  10,
                                );
                                setState(() => _dobCtrl.text = date);
                              }
                            },
                            validator: (v) =>
                                Validators.field(v, name: 'Date of Birth'),
                          ),
                          const SizedBox(height: AppDimens.md),

                          // ── Country ────────────────────────────────────────
                          FieldLabel(label: 'Country', isRequired: true),
                          const SizedBox(height: AppDimens.smMd),
                          CustomComboBox(
                            items: const [
                              DropdownMenuItem(
                                value: "AU",
                                child: Text(
                                  "Australia",
                                  style: TextStyle(
                                    fontSize: AppDimens.fontMd,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                            selectedIndex: _selectedCountryIndex,
                            onChanged: (index) => setState(() {
                              _selectedCountryIndex = index;
                              _selectedCountryErr = null;
                            }),
                            hintText: "Select Country",
                            errorText: _selectedCountryErr,
                            border: BorderSide(
                              width: 1,
                              color: AppColors.cardBorder,
                            ),
                          ),
                          const SizedBox(height: AppDimens.md),

                          // ── Street Address ────────────────────────────────────────
                          FieldLabel(label: 'Street Address', isRequired: true),
                          const SizedBox(height: AppDimens.smMd),
                          CustomTextField(
                            controller: _addressCtrl,
                            hint: 'Enter street address',
                            keyboardType: TextInputType.streetAddress,
                            validator: (v) => Validators.field(
                              v,
                              name: 'Street Address',
                              minLength: 3,
                            ),
                          ),
                          const SizedBox(height: AppDimens.md),

                          // ── State (Custom Paginated Dropdown) ─────────────────────────
                          CustomPaginatedSearchableDropdown<
                            GetStateResponseData
                          >(
                            labelText: "State",
                            labelTextColor: AppColors.textPrimary,
                            labelTextSize: AppDimens.fontMd,
                            labelWeight: FontWeight.w600,
                            hintText: _isLoadingState
                                ? "Loading..."
                                : "Search and select state...",
                            isRequired: true,
                            enabled: !_isLoadingState,
                            defaultLabel: _selectedStateLabel,
                            errorText: _selectedStateErr,
                            itemLabel: (stateItem) => stateItem.label,
                            padding: EdgeInsetsGeometry.symmetric(
                              horizontal: AppDimens.md,
                              vertical: AppDimens.smMd,
                            ),
                            fontSize: AppDimens.fontMd,
                            border: const BorderSide(
                              width: 1,
                              color: AppColors.cardBorder,
                            ),
                            onSearch: (query, page, limit) async {
                              final response = await ref
                                  .read(
                                    accountSettingsViewModelProvider.notifier,
                                  )
                                  .getStates(
                                    request: GetStateRequest(
                                      search: query,
                                      page: page,
                                      limit: limit,
                                    ),
                                  );
                              final list = response?.data?.items ?? [];
                              _states = list;
                              return list;
                            },
                            onItemSelected: (selectedState) {
                              setState(() {
                                _selectedStateId = selectedState.value;
                                _selectedStateLabel = selectedState.label;
                                _selectedStateErr = null;

                                // Flush out outdated suburbs securely
                                _selectedSuburbId = null;
                                _selectedSuburbLabel = null;
                                _suburbs = [];

                                _fetchSuburbs(selectedState.value);
                              });
                            },
                          ),
                          const SizedBox(height: AppDimens.md),

                          // ── Suburb (Custom Paginated Dropdown) ────────────────────────
                          CustomPaginatedSearchableDropdown<
                            GetSuburbResponseData
                          >(
                            labelText: "Suburb",
                            hintText: _isLoadingSuburb
                                ? "Loading..."
                                : "Search and select suburb...",
                            isRequired: true,
                            labelTextColor: AppColors.textPrimary,
                            labelTextSize: AppDimens.fontMd,
                            labelWeight: FontWeight.w600,
                            enabled:
                                _selectedStateLabel != null &&
                                !_isLoadingSuburb,
                            defaultLabel: _selectedSuburbLabel,
                            errorText: _selectedSuburbErr,
                            padding: EdgeInsetsGeometry.symmetric(
                              horizontal: AppDimens.md,
                              vertical: AppDimens.smMd,
                            ),
                            fontSize: AppDimens.fontMd,
                            itemLabel: (suburbItem) => suburbItem.label,
                            border: const BorderSide(
                              width: 1,
                              color: AppColors.cardBorder,
                            ),
                            onSearch: (query, page, limit) async {
                              if (_selectedStateId == null) return [];
                              final response = await ref
                                  .read(
                                    accountSettingsViewModelProvider.notifier,
                                  )
                                  .getSuburbs(
                                    request: GetSuburbRequest(
                                      stateId: _selectedStateId!,
                                      search: query,
                                      page: page,
                                      limit: limit,
                                    ),
                                  );
                              final list = response?.data?.items ?? [];
                              _suburbs = list;
                              return list;
                            },
                            onItemSelected: (selectedSuburb) {
                              setState(() {
                                _selectedSuburbId = selectedSuburb.value;
                                _selectedSuburbLabel = selectedSuburb.label;
                                _selectedSuburbErr = null;

                                // Auto populate matching postcode
                                if (selectedSuburb.postalcode != null &&
                                    selectedSuburb.postalcode!.isNotEmpty) {
                                  _postCodeCtrl.text =
                                      selectedSuburb.postalcode!;
                                }
                              });
                            },
                          ),
                          const SizedBox(height: AppDimens.md),

                          // ── Post Code ────────────────────────────────────────
                          FieldLabel(label: 'Post Code', isRequired: true),
                          const SizedBox(height: AppDimens.smMd),
                          CustomTextField(
                            controller: _postCodeCtrl,
                            hint: 'Enter post code',
                            keyboardType: TextInputType.streetAddress,
                            validator: (v) => Validators.field(
                              v,
                              name: 'Post Code',
                              minLength: 3,
                              maxLength: 12,
                            ),
                          ),
                          const SizedBox(height: AppDimens.md),

                          PrimaryButton(
                            label: 'Save Changes',
                            isLoading: _isSaving,
                            onPressed: _isSaving ? () {} : _onSaveChanges,
                          ),
                          const SizedBox(height: AppDimens.md),
                          PrimaryButton(
                            label: 'Delete Account',
                            isOutlined: true,
                            textColor: AppColors.error,
                            color: AppColors.error.withValues(alpha: 0.1),
                            onPressed: _onDeleteAccount,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Center _buildProfilePhoto() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        spacing: AppDimens.sm,
        children: [
          GestureDetector(
            onTap: _isUploadingAvatar ? null : _pickAndUploadAvatar,
            child: Stack(
              children: [
                ProfilePic(
                  imageUrl: _avatarUrl,
                  placeholder: _fNameCtrl.text,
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
          Text(
            "Profile Photo",
            style: GoogleFonts.inter(
              fontSize: AppDimens.fontMdLg,
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            "JPG, PNG or GIF, Max 2MB.",
            style: GoogleFonts.inter(
              fontSize: AppDimens.fontSmMd,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _fetchProfile({bool showFullLoader = true}) async {
    if (showFullLoader) setState(() => _isLoading = true);

    try {
      final profile = await ref
          .read(accountSettingsViewModelProvider.notifier)
          .getProfile();

      await _fetchStates();

      _isProfileExist = profile?.isProfileComplete() ?? false;

      // If profile is exit.
      if (_isProfileExist == true) {
        final initialStateName = profile!.data!.state;
        final initialSuburbName = profile.data!.suburb;

        _selectedStateLabel = initialStateName;
        _selectedSuburbLabel = initialSuburbName;

        final foundState = _states
            .where(
              (e) => e.label.toLowerCase() == initialStateName?.toLowerCase(),
            )
            .firstOrNull;

        if (foundState != null) {
          _selectedStateId = foundState.value;
          await _fetchSuburbs(foundState.value);

          final foundSuburb = _suburbs
              .where(
                (e) =>
                    e.label.toLowerCase() == initialSuburbName?.toLowerCase(),
              )
              .firstOrNull;

          if (foundSuburb != null) {
            _selectedSuburbId = foundSuburb.value;
          }
        }
      }

      _isPhoneVerified = profile!.data?.phone != null
          ? profile.data?.phoneVerified
          : null;

      _fillUpForm(profile.data!);

      setState(() => _isLoading = false);
    } catch (e) {
      log('ERROR: $runtimeType @_fetchProfile => $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _fetchStates() async {
    setState(() => _isLoadingState = true);
    try {
      final response = await ref
          .read(accountSettingsViewModelProvider.notifier)
          .getStates(
            request: GetStateRequest(limit: AppConstants.defaultLimitSize),
          );

      if (response?.data != null) {
        setState(() {
          _states = response?.data?.items ?? <GetStateResponseData>[];
          _isLoadingState = false;
        });
      }
    } catch (e) {
      log('ERROR: $runtimeType @_loadStates => $e');
      setState(() => _isLoadingState = false);
    }
  }

  Future<void> _fetchSuburbs(String stateId) async {
    setState(() => _isLoadingSuburb = true);
    try {
      final response = await ref
          .read(accountSettingsViewModelProvider.notifier)
          .getSuburbs(
            request: GetSuburbRequest(
              stateId: stateId,
              limit: AppConstants.defaultLimitSize,
            ),
          );

      if (response != null && response.data != null) {
        setState(() {
          _suburbs = response.data!.items;
          _isLoadingSuburb = false;
        });
      }
    } catch (e) {
      log('ERROR: $runtimeType @_fetchSuburbs => $e');
      setState(() => _isLoadingSuburb = false);
    }
  }

  void _fillUpForm(GetProfileResponseData profile) {
    try {
      _avatarUrl = profile.avatarUrl ?? '';
      _fNameCtrl.text = profile.firstName ?? '';
      _lNameCtrl.text = profile.lastName ?? '';
      _emailCtrl.text = profile.email ?? '';
      _parsePhoneNumber(profile.phone ?? '');
      _dobCtrl.text = profile.dateOfBirth ?? '';

      _selectedCountryIndex = countries.indexWhere(
        (el) => el.toLowerCase() == profile.country?.toLowerCase(),
      );
      if (_selectedCountryIndex == -1) _selectedCountryIndex = 0;
      _selectedCountryErr = null;

      _selectedStateLabel = profile.state;
      _selectedSuburbLabel = profile.suburb;
      _selectedStateErr = null;
      _selectedSuburbErr = null;

      _addressCtrl.text = profile.streetAddress ?? '';
      _postCodeCtrl.text = profile.postcode ?? '';

      setState(() {});
    } catch (e) {
      log('ERROR: $runtimeType @_fillUpForm => $e');
    }
  }

  Future<void> _onSaveChanges() async {
    // Dropdown extra form assertions
    setState(() {
      _selectedStateErr = _selectedStateLabel == null
          ? "State is required"
          : null;
      _selectedSuburbErr = _selectedSuburbLabel == null
          ? "Suburb is required"
          : null;

      _phoneError = Validators.phoneDigits(_phoneCtrl.text.trim());
    });

    final isValid = _formKey.currentState?.validate();
    if (isValid == false ||
        _selectedStateErr != null ||
        _selectedSuburbErr != null ||
        _phoneError != null)
      return;

    setState(() => _isSaving = true);
    try {
      if (_isProfileExist == true) {
        await _onUpdateProfile();
      } else {
        await _onCreateProfile();
      }
    } catch (e) {
      log('ERROR: $runtimeType @_onSaveChanges => $e');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _onCreateProfile() async {
    try {
      final request = CreateProfileRequest(
        firstName: _fNameCtrl.text.trim(),
        lastName: _lNameCtrl.text.trim(),
        phone: _selectedCountryCode + _phoneCtrl.text.trim(),
        country: countries[_selectedCountryIndex],
        streetAddress: _addressCtrl.text.trim(),
        state: _selectedStateLabel ?? '',
        suburb: _selectedSuburbLabel ?? '',
        postcode: _postCodeCtrl.text.trim(),
        dateOfBirth: _dobCtrl.text.trim(),
      );

      final response = await ref
          .read(accountSettingsViewModelProvider.notifier)
          .createProfile(request: request);

      if (response?.success == true) {
        if (mounted) {
          final message = response?.message ?? 'Profile created successfully';
          _showSnackBar(message, context: context);
          await _fetchProfile(showFullLoader: false);
        }
      } else {
        if (mounted && response?.message != null) {
          _showSnackBar(response!.message!, context: context);
        }
      }
    } on DioException catch (e) {
      if (mounted) {
        final message = e.response?.data['message'] ?? 'Something went wrong';
        _showSnackBar(message, context: context, color: AppColors.error);
      }
    } catch (e) {
      log('ERROR: $runtimeType @_onCreateProfile => $e');
    }
  }

  Future<void> _onUpdateProfile() async {
    try {
      final request = PatchProfileRequest(
        firstName: _fNameCtrl.text.trim(),
        lastName: _lNameCtrl.text.trim(),
        phone: _selectedCountryCode + _phoneCtrl.text.trim(),
        dateOfBirth: _dobCtrl.text.trim(),
        country: countries[_selectedCountryIndex],
        streetAddress: _addressCtrl.text.trim(),
        state: _selectedStateLabel,
        suburb: _selectedSuburbLabel,
        postcode: _postCodeCtrl.text,
      );

      final response = await ref
          .read(accountSettingsViewModelProvider.notifier)
          .updateProfile(request: request);

      if (mounted) {
        final message = response?.message ?? 'Profile updated successfully';
        _showSnackBar(message, context: context);
      }
      ref.invalidate(navProfileProvider);
      await _fetchProfile(showFullLoader: false);
    } on DioException catch (e) {
      if (mounted) {
        final message = e.response?.data['message'] ?? 'Something went wrong';
        _showSnackBar(message, context: context, color: AppColors.error);
      }
    } catch (e) {
      log('ERROR: $runtimeType @_onUpdateProfile => $e');
    }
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
        _showSnackBar('Profile photo updated.', context: context);
      }
    } catch (e) {
      log('ERROR: $runtimeType @_pickAndUploadAvatar => $e');
      if (mounted) {
        _showSnackBar(
          'Upload error: $e',
          context: context,
          color: AppColors.error,
        );
      }
    } finally {
      if (mounted) setState(() => _isUploadingAvatar = false);
    }
  }

  Future<DateTime?> _showDatePicker(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(Duration(days: 365 * 18)),
      firstDate: DateTime(1900),
      lastDate: subtractYears(DateTime.now(), AppConstants.defaultLegalAgeYear),
    );
    return picked;
  }

  void _showSnackBar(
    String msg, {
    required BuildContext context,
    Color color = Colors.green,
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg), backgroundColor: color));
  }

  void _onDeleteAccount() {
    context.push(RouteNames.deleteAccount);
  }
}
