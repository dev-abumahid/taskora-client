import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:service_marketplace_au_frontend/core/utils/validators.dart';
import 'package:service_marketplace_au_frontend/features/common/completeness/viewmodel/profile_provider_completeness_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/view/web/widget/delete_account_section.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/view/web/widget/profile_info_view.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/file_upload_helper.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart'; // Added layout utility imports
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/get_employees/get_employees_response_data.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/job_type_skill_group.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/patch_employee/patch_employee_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/patch_professional_details/patch_professional_details_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/patch_work_info/patch_work_info_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/post_employee/post_employee_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/post_professional_details/post_professional_details_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/post_work_info/post_work_info_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/view/widgets/job_type_skills_section.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/viewmodel/account_settings_provider_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/viewmodel/skills_provider.dart';
import 'package:service_marketplace_au_frontend/features/storage/model/storage_folder.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_combo_box.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_input_box.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/profile_pic.dart';

// ---------------------------------------------------------------------------
// Profile Tab – scrollable column with four sections
// ---------------------------------------------------------------------------
class ProviderProfileTabView extends ConsumerStatefulWidget {
  const ProviderProfileTabView({super.key});

  @override
  ConsumerState<ProviderProfileTabView> createState() =>
      _ProviderProfileTabViewState();
}

class _ProviderProfileTabViewState
    extends ConsumerState<ProviderProfileTabView> {
  @override
  Widget build(BuildContext context) {
    // Watch provider directly inside the build method
    final completenessAsync = ref.watch(providerCompletenessViewModelProvider);

    final isProfileComplete = completenessAsync.when(
      data: (data) => data?.profile == "completed",
      loading: () => false,
      error: (_, _) => false,
    );

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppDimens.lg,
        children: [
          const ProfileInfoView(isProvider: true),
          _ProfessionalDetailsSection(isProfileComplete: isProfileComplete),
          _AddEmployeeSection(isProfileComplete: isProfileComplete),
          _WorkInfoSection(isProfileComplete: isProfileComplete),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: const DeleteAccountSection(),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shared section card
// ---------------------------------------------------------------------------
class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 720),
      padding: const EdgeInsets.all(AppDimens.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        boxShadow: const [
          BoxShadow(
            color: Color(0x407E7E7E),
            offset: Offset(0, 0),
            blurRadius: 9.2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: AppDimens.fontXl2,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppDimens.sm),
          Divider(color: AppColors.cardBorder, thickness: 1),
          const SizedBox(height: AppDimens.md),
          child,
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 1. Profile Info
// ---------------------------------------------------------------------------
// class _ProfileInfoSection extends ConsumerStatefulWidget {
//   const _ProfileInfoSection();

//   @override
//   ConsumerState<_ProfileInfoSection> createState() =>
//       _ProfileInfoSectionState();
// }

// class _ProfileInfoSectionState extends ConsumerState<_ProfileInfoSection> {
//   final _firstNameController = TextEditingController();
//   final _lastNameController = TextEditingController();
//   final _emailController = TextEditingController();
//   final _phoneController = TextEditingController();
//   final _countryController = TextEditingController();
//   final _addressController = TextEditingController();
//   final _postalController = TextEditingController();
//   String dobText = "";

//   List<GetStateResponseData> _states = [];
//   List<GetSuburbResponseData> _suburbs = [];
//   String? _avatarUrl;
//   bool _isUploadingAvatar = false;
//   bool _profileExists = false;
//   bool _isLoading = true;
//   bool _isStatesLoading = false;
//   String? _statesFetchError;
//   String? _suburbFetchError;
//   int _stateIndex = -1;
//   int _suburbIndex = -1;
//   int _countryIndex = -1;
//   String _selectedCountryCode = '+61';
//   final List<String> _countries = ["AU"];
//   String? _selectedStateLabel;
//   String? _selectedSuburbLabel;

//   String? _firstNameError;
//   String? _emailError;
//   String? _phoneError;
//   String? _countryError;
//   String? _addressError;
//   String? _postalError;
//   String? _stateError;
//   String? _suburbError;
//   String? _dobError;

//   bool? _isPhoneVerified;

//   bool _isSuburbsLoading = false;
//   bool _isSuburbLoading = false;

//   @override
//   void initState() {
//     super.initState();
//     _loadData();
//   }

//   Future<void> _loadData() async {
//     try {
//       final data = await ref
//           .read(accountSettingsViewModelProvider.notifier)
//           .getProfile();

//       if (!mounted) return;

//       if (data != null) {
//         final profileExists = data.phone != null;
//         setState(() {
//           _profileExists = profileExists;
//           _firstNameController.text = data.firstName ?? '';
//           _lastNameController.text = data.lastName ?? '';
//           _emailController.text = data.email ?? '';
//           _parsePhoneNumber(data.phone ?? '');
//           _countryIndex = data.country == 'AU' ? 0 : -1;
//           _countryController.text = data.country ?? '';
//           _addressController.text = data.streetAddress ?? '';
//           _postalController.text = data.postcode ?? '';
//           dobText = data.dateOfBirth ?? '';
//           _avatarUrl = data.avatarUrl;
//           _isPhoneVerified = data.phoneVerified;
//           _selectedStateLabel = data.state;
//           _selectedSuburbLabel = data.suburb;
//         });
//         _loadStates(initialState: data.state, initialSuburb: data.suburb);
//       } else {
//         final user = sb.Supabase.instance.client.auth.currentUser;
//         setState(() {
//           _profileExists = false;
//           if (user != null) {
//             final meta = user.userMetadata;
//             _firstNameController.text =
//                 (meta?['first_name'] as String? ?? '').isNotEmpty
//                 ? meta!['first_name'] as String
//                 : (meta?['full_name'] as String? ?? '').split(' ').first;
//             _lastNameController.text =
//                 (meta?['last_name'] as String? ?? '').isNotEmpty
//                 ? meta!['last_name'] as String
//                 : (meta?['full_name'] as String? ?? '').contains(' ')
//                 ? (meta!['full_name'] as String).split(' ').skip(1).join(' ')
//                 : '';
//             _emailController.text = user.email ?? '';
//           }
//         });
//         _loadStates();
//       }

//       if (mounted) setState(() => _isLoading = false);
//     } catch (_) {
//       if (mounted) {
//         await _loadStates();
//         setState(() => _isLoading = false);
//       }
//     }
//   }

//   Future<void> _loadStates({
//     String? initialState,
//     String? initialSuburb,
//   }) async {
//     setState(() {
//       _isStatesLoading = true;
//       _statesFetchError = null;
//     });
//     try {
//       final response = await ref
//           .read(accountSettingsViewModelProvider.notifier)
//           .getStates(
//             request: GetStateRequest(limit: AppConstants.defaultLimitSize),
//           );
//       if (mounted) {
//         if (response != null && response.data != null) {
//           setState(() {
//             _states = response.data!.items;
//             if (initialState != null) {
//               _stateIndex = _states.indexWhere((s) => s.label == initialState);
//               if (_stateIndex != -1) {
//                 _loadSuburbs(
//                   _states[_stateIndex].value,
//                   initialSuburb: initialSuburb,
//                 );
//               }
//             }
//           });
//         } else {
//           setState(() => _statesFetchError = "Failed to load states");
//         }
//       }
//     } catch (e) {
//       if (mounted) setState(() => _statesFetchError = "Error loading states");
//     } finally {
//       if (mounted) setState(() => _isStatesLoading = false);
//     }
//   }

//   void _parsePhoneNumber(String fullPhone) {
//     const codes = ['+61', '+1', '+44', '+64', '+91', '+49', '+33', '+81'];
//     for (final code in codes) {
//       if (fullPhone.startsWith(code)) {
//         _selectedCountryCode = code;
//         _phoneController.text = fullPhone.substring(code.length);
//         return;
//       }
//     }
//     _phoneController.text = fullPhone;
//   }

//   Future<void> _loadSuburbs(String stateId, {String? initialSuburb}) async {
//     setState(() {
//       _isSuburbsLoading = true;
//       _suburbFetchError = null;
//     });
//     try {
//       final response = await ref
//           .read(accountSettingsViewModelProvider.notifier)
//           .getSuburbs(
//             request: GetSuburbRequest(
//               stateId: stateId,
//               limit: AppConstants.defaultLimitSize,
//             ),
//           );
//       if (mounted) {
//         if (response != null && response.data != null) {
//           setState(() {
//             _suburbs = response.data!.items;
//             if (initialSuburb != null) {
//               _suburbIndex = _suburbs.indexWhere(
//                 (c) => c.label == initialSuburb,
//               );
//             }
//           });
//         } else {
//           setState(() => _suburbFetchError = "Failed to load suburbs");
//         }
//       }
//     } catch (e) {
//       if (mounted) setState(() => _suburbFetchError = "Error loading suburbs");
//     } finally {
//       if (mounted) setState(() => _isSuburbsLoading = false);
//     }
//   }

//   @override
//   void dispose() {
//     _firstNameController.dispose();
//     _lastNameController.dispose();
//     _emailController.dispose();
//     _phoneController.dispose();
//     _countryController.dispose();
//     _addressController.dispose();
//     _postalController.dispose();
//     super.dispose();
//   }

//   Future<void> _pickAndUploadAvatar() async {
//     setState(() => _isUploadingAvatar = true);
//     try {
//       final uploaded = await FileUploadHelper().pickAndUploadSingleFile(
//         folder: StorageFolder.profile,
//         type: FileType.image,
//       );
//       if (uploaded == null) return;
//       if (!mounted) return;
//       setState(() => _avatarUrl = uploaded.blobUrl);
//       await ref
//           .read(accountSettingsViewModelProvider.notifier)
//           .updateProfile(
//             request: PatchProfileRequest(avatarUrl: uploaded.blobUrl),
//           );
//       ref.invalidate(navProfileProvider);
//       if (mounted) {
//         ScaffoldMessenger.of(
//           context,
//         ).showSnackBar(const SnackBar(content: Text('Profile photo updated.')));
//       }
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Upload error: $e'),
//             backgroundColor: Colors.redAccent,
//           ),
//         );
//       }
//     } finally {
//       if (mounted) setState(() => _isUploadingAvatar = false);
//     }
//   }

//   Future<void> _submit() async {
//     setState(() {
//       _firstNameError = _firstNameController.text.isEmpty
//           ? "First name is required"
//           : null;
//       if (_emailController.text.isEmpty) {
//         _emailError = "Email is required";
//       } else if (!_emailController.text.contains('@')) {
//         _emailError = "Enter a valid email address";
//       } else {
//         _emailError = null;
//       }
//       final phoneRegex = RegExp(r'^[0-9]+$');
//       if (_phoneController.text.isEmpty) {
//         _phoneError = "Phone number is required";
//       } else if (!phoneRegex.hasMatch(_phoneController.text)) {
//         _phoneError = "Use format: 400000000";
//       } else {
//         _phoneError = null;
//       }
//       _countryError = _countryIndex == -1 ? "Country is required" : null;
//       _addressError = _addressController.text.isEmpty
//           ? "Street address is required"
//           : null;
//       _postalError = _postalController.text.isEmpty
//           ? "Postal code is required"
//           : null;
//       _stateError = _stateIndex == -1 ? "Please select a state" : null;
//       _suburbError = _suburbIndex == -1 ? "Please select a suburb" : null;
//       _dobError = dobText.isEmpty ? "Date of birth is required" : null;
//     });

//     if (_firstNameError != null ||
//         _emailError != null ||
//         _phoneError != null ||
//         _countryError != null ||
//         _addressError != null ||
//         _postalError != null ||
//         _stateError != null ||
//         _suburbError != null ||
//         _dobError != null)
//       return;

//     if (_profileExists) {
//       final request = PatchProfileRequest(
//         firstName: _firstNameController.text,
//         lastName: _lastNameController.text,
//         phone: _selectedCountryCode + _phoneController.text,
//         country: _countryIndex != -1 ? _countries[_countryIndex] : null,
//         streetAddress: _addressController.text,
//         state: _stateIndex != -1 ? _states[_stateIndex].label : null,
//         suburb: _suburbIndex != -1 ? _suburbs[_suburbIndex].label : null,
//         postcode: _postalController.text,
//         dateOfBirth: dobText,
//       );

//       final result = await ref
//           .read(accountSettingsViewModelProvider.notifier)
//           .updateProfile(request: request);

//       if (mounted) {
//         if (result.hasError) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(
//               content: Text(result.error.toString()),
//               backgroundColor: Colors.red,
//             ),
//           );
//         } else {
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(content: Text("Profile updated successfully")),
//           );
//           ref.invalidate(navProfileProvider);
//           await _loadData();
//         }
//       }
//     } else {
//       final request = CreateProfileRequest(
//         firstName: _firstNameController.text,
//         lastName: _lastNameController.text,
//         phone: _selectedCountryCode + _phoneController.text,
//         country: _countryIndex != -1 ? _countries[_countryIndex] : '',
//         streetAddress: _addressController.text,
//         state: _stateIndex != -1 ? _states[_stateIndex].label : '',
//         suburb: _suburbIndex != -1 ? _suburbs[_suburbIndex].label : '',
//         postcode: _postalController.text,
//         avatarUrl: _avatarUrl,
//         dateOfBirth: dobText,
//       );

//       final response = await ref
//           .read(accountSettingsViewModelProvider.notifier)
//           .createProfile(request: request);

//       if (mounted) {
//         if (response != null && response.success == true) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(content: Text("Profile created successfully")),
//           );
//           ref.invalidate(navProfileProvider);
//           await _loadData();
//         }
//       }
//     }
//   }

//   Widget _buildFieldWrapper({required bool isMobile, required Widget child}) {
//     return isMobile ? child : Expanded(child: child);
//   }

//   @override
//   Widget build(BuildContext context) {
//     if (_isLoading) {
//       return const _SectionCard(
//         title: "Profile Info",
//         child: Center(child: CircularProgressIndicator()),
//       );
//     }
//     final isMobile = LayoutUtils.isMobileOrTablet(context);

//     return _SectionCard(
//       title: "Profile Info",
//       child: Column(
//         spacing: AppDimens.smMd,
//         children: [
//           Row(
//             spacing: AppDimens.sm,
//             children: [
//               GestureDetector(
//                 onTap: _isUploadingAvatar ? null : _pickAndUploadAvatar,
//                 child: Stack(
//                   children: [
//                     ProfilePic(
//                       imageUrl: _avatarUrl ?? "",
//                       placeholder: _firstNameController.text,
//                       imageCircular: true,
//                     ),
//                     if (_isUploadingAvatar)
//                       Positioned.fill(
//                         child: DecoratedBox(
//                           decoration: const BoxDecoration(
//                             color: Colors.black38,
//                             shape: BoxShape.circle,
//                           ),
//                           child: const Center(
//                             child: SizedBox(
//                               width: 24,
//                               height: 24,
//                               child: CircularProgressIndicator(
//                                 strokeWidth: 2,
//                                 color: Colors.white,
//                               ),
//                             ),
//                           ),
//                         ),
//                       )
//                     else
//                       Positioned(
//                         bottom: 0,
//                         right: 0,
//                         child: Container(
//                           padding: const EdgeInsets.all(AppDimens.xs),
//                           decoration: const BoxDecoration(
//                             color: AppColors.primary,
//                             shape: BoxShape.circle,
//                           ),
//                           child: const Icon(
//                             Icons.camera_alt_outlined,
//                             color: Colors.white,
//                             size: AppDimens.iconSm,
//                           ),
//                         ),
//                       ),
//                   ],
//                 ),
//               ),
//               Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 spacing: AppDimens.sm,
//                 children: [
//                   Text(
//                     "Profile Photo",
//                     style: TextStyle(
//                       fontSize: AppDimens.fontMdLg,
//                       color: AppColors.textPrimary,
//                       fontWeight: FontWeight.w500,
//                     ),
//                   ),
//                   Text(
//                     "JPG, PNG or GIF, Max 2MB.",
//                     style: TextStyle(
//                       fontSize: AppDimens.fontSmMd,
//                       color: AppColors.textSecondary,
//                       fontWeight: FontWeight.w400,
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//           Flex(
//             direction: isMobile ? Axis.vertical : Axis.horizontal,
//             spacing: AppDimens.smMd,
//             children: [
//               _buildFieldWrapper(
//                 isMobile: isMobile,
//                 child: CustomInputBox(
//                   controller: _firstNameController,
//                   labelText: "First Name",
//                   hintText: "Enter first name",
//                   isEditMode: true,
//                   isRequired: true,
//                   errorText: _firstNameError,
//                   onChanged: (_) => setState(() => _firstNameError = null),
//                   border: BorderSide(width: 1, color: AppColors.cardBorder),
//                 ),
//               ),
//               _buildFieldWrapper(
//                 isMobile: isMobile,
//                 child: CustomInputBox(
//                   controller: _lastNameController,
//                   labelText: "Last Name",
//                   isEditMode: true,
//                   hintText: "Enter last name",
//                   border: BorderSide(width: 1, color: AppColors.cardBorder),
//                 ),
//               ),
//             ],
//           ),
//           CustomInputBox(
//             controller: _emailController,
//             labelText: "Email",
//             errorText: _emailError,
//             isEditMode: true,
//             isRequired: true,
//             hintText: "Enter Email",
//             postIconPath: _emailController.text.isNotEmpty
//                 ? Icons.lock_outline
//                 : null,
//             enabled: _emailController.text.isEmpty,
//             border: BorderSide(width: 1, color: AppColors.cardBorder),
//           ),
//           Flex(
//             direction: isMobile ? Axis.vertical : Axis.horizontal,
//             spacing: AppDimens.smMd,
//             children: [
//               _buildFieldWrapper(
//                 isMobile: isMobile,
//                 child: PhoneInputField(
//                   selectedCode: _selectedCountryCode,
//                   onCodeChanged: (code) =>
//                       setState(() => _selectedCountryCode = code),
//                   controller: _phoneController,
//                   errorText: _phoneError,
//                   isVerified: _isPhoneVerified,
//                   onChanged: (val) => setState(() => _phoneError = null),
//                 ),
//               ),
//               _buildFieldWrapper(
//                 isMobile: isMobile,
//                 child: CustomComboBox(
//                   items: const [
//                     DropdownMenuItem(value: "AU", child: Text("Australia")),
//                   ],
//                   selectedIndex: _countryIndex,
//                   onChanged: (index) => setState(() {
//                     _countryIndex = index;
//                     _countryError = null;
//                     _countryController.text = _countries[index];
//                   }),
//                   labelText: "Country",
//                   isRequired: true,
//                   hintText: "Select Country",
//                   errorText: _countryError,
//                   border: BorderSide(width: 1, color: AppColors.cardBorder),
//                 ),
//               ),
//             ],
//           ),
//           Flex(
//             direction: isMobile ? Axis.vertical : Axis.horizontal,
//             spacing: AppDimens.smMd,
//             children: [
//               _buildFieldWrapper(
//                 isMobile: isMobile,
//                 child: CustomInputBox(
//                   controller: _addressController,
//                   labelText: "Street address",
//                   hintText: "Enter Street address",
//                   isEditMode: true,
//                   isRequired: true,
//                   errorText: _addressError,
//                   onChanged: (_) => setState(() => _addressError = null),
//                   border: BorderSide(width: 1, color: AppColors.cardBorder),
//                 ),
//               ),
//               _buildFieldWrapper(
//                 isMobile: isMobile,
//                 child: CustomPaginatedSearchableDropdown<GetStateResponseData>(
//                   labelText: "State",
//                   hintText: "Search and select state...",
//                   isRequired: true,
//                   enabled: !_isStatesLoading,
//                   border: const BorderSide(
//                     width: 1,
//                     color: AppColors.cardBorder,
//                   ),
//                   defaultLabel: _selectedStateLabel,
//                   errorText: _statesFetchError ?? _stateError,
//                   itemLabel: (stateItem) => stateItem.label,
//                   onSearch: (query, page, limit) async {
//                     final response = await ref
//                         .read(accountSettingsViewModelProvider.notifier)
//                         .getStates(
//                           request: GetStateRequest(
//                             search: query,
//                             page: page,
//                             limit: limit,
//                           ),
//                         );
//                     return response?.data?.items ?? [];
//                   },
//                   onItemSelected: (selectedState) {
//                     setState(() {
//                       _selectedStateLabel = selectedState.label;
//                       _stateError = null;

//                       // 💡 FIX 1: Update the index that _submit() uses for validation
//                       _stateIndex = _states.indexWhere(
//                         (s) => s.label == selectedState.label,
//                       );

//                       // Clear out previous suburb data cleanly
//                       _selectedSuburbLabel = null;
//                       _suburbIndex = -1;
//                       _suburbError = null;
//                       _suburbs = [];

//                       _loadSuburbs(selectedState.value);
//                     });
//                   },
//                 ),
//               ),
//             ],
//           ),
//           Flex(
//             direction: isMobile ? Axis.vertical : Axis.horizontal,
//             spacing: AppDimens.smMd,
//             children: [
//               _buildFieldWrapper(
//                 isMobile: isMobile,
//                 child: CustomPaginatedSearchableDropdown<GetSuburbResponseData>(
//                   // 💡 FIX 2: ValueKey ensures the dropdown safely maintains its internal state
//                   // when selecting a suburb, but clears properly if the state changes.
//                   key: ValueKey('suburb_dropdown_field_${_selectedStateLabel}'),
//                   labelText: "Suburb",
//                   hintText: _isSuburbLoading ? "Loading..." : "Select suburb",
//                   isRequired: true,
//                   defaultLabel: _selectedSuburbLabel,
//                   enabled: _selectedStateLabel != null && !_isSuburbsLoading,
//                   border: const BorderSide(
//                     width: 1,
//                     color: AppColors.cardBorder,
//                   ),
//                   errorText: _suburbFetchError ?? _suburbError,
//                   itemLabel: (suburbItem) => suburbItem.label,
//                   onSearch: (query, page, limit) async {
//                     if (_selectedStateLabel == null || _states.isEmpty) {
//                       return [];
//                     }

//                     try {
//                       final currentStateObj = _states.firstWhere(
//                         (s) => s.label == _selectedStateLabel,
//                       );

//                       final response = await ref
//                           .read(accountSettingsViewModelProvider.notifier)
//                           .getSuburbs(
//                             request: GetSuburbRequest(
//                               stateId: currentStateObj.value,
//                               search: query,
//                               page: page,
//                               limit: limit,
//                             ),
//                           );

//                       // Keep our local backup list updated for pagination indexing if needed
//                       if (page == 1) {
//                         _suburbs = response?.data?.items ?? [];
//                       } else {
//                         _suburbs.addAll(response?.data?.items ?? []);
//                       }

//                       return response?.data?.items ?? [];
//                     } catch (_) {
//                       return [];
//                     }
//                   },
//                   onItemSelected: (selectedSuburb) {
//                     setState(() {
//                       _selectedSuburbLabel = selectedSuburb.label;
//                       _suburbError = null;

//                       // 💡 FIX 3: Ensure the local list contains this item and update the validation index
//                       if (!_suburbs.any(
//                         (s) => s.label == selectedSuburb.label,
//                       )) {
//                         _suburbs.add(selectedSuburb);
//                       }
//                       _suburbIndex = _suburbs.indexWhere(
//                         (s) => s.label == selectedSuburb.label,
//                       );

//                       if (selectedSuburb.postalcode != null &&
//                           selectedSuburb.postalcode!.isNotEmpty) {
//                         _postalController.text = selectedSuburb.postalcode!;
//                         _postalError = null;
//                       }
//                     });
//                   },
//                 ),
//               ),
//               _buildFieldWrapper(
//                 isMobile: isMobile,
//                 child: CustomInputBox(
//                   controller: _postalController,
//                   hintText: "Enter Postal",
//                   labelText: "Postal Code",
//                   isEditMode: true,
//                   isRequired: true,
//                   errorText: _postalError,
//                   onChanged: (_) => setState(() => _postalError = null),
//                   border: BorderSide(width: 1, color: AppColors.cardBorder),
//                 ),
//               ),
//             ],
//           ),
//           Flex(
//             direction: isMobile ? Axis.vertical : Axis.horizontal,
//             children: [
//               PrimaryButton(
//                 width: isMobile ? double.infinity : 200,
//                 height: 50,
//                 label: "Save Changes",
//                 onPressed: _submit,
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
// }

// ---------------------------------------------------------------------------
// Local helper – represents an attachment that may be pending upload
// ---------------------------------------------------------------------------
class _AttachmentEntry {
  final String? url;
  final Uint8List? localBytes;
  final String? localFileName;
  final int sortOrder;

  const _AttachmentEntry({
    this.url,
    this.localBytes,
    this.localFileName,
    required this.sortOrder,
  });

  bool get isPending => url == null && localBytes != null;

  _AttachmentEntry withUrl(String uploadedUrl) =>
      _AttachmentEntry(url: uploadedUrl, sortOrder: sortOrder);
}

// ---------------------------------------------------------------------------
// 2. Professional Details
// ---------------------------------------------------------------------------
class _ProfessionalDetailsSection extends ConsumerStatefulWidget {
  final bool isProfileComplete;
  const _ProfessionalDetailsSection({required this.isProfileComplete});

  @override
  ConsumerState<_ProfessionalDetailsSection> createState() =>
      _ProfessionalDetailsSectionState();
}

class _ProfessionalDetailsSectionState
    extends ConsumerState<_ProfessionalDetailsSection> {
  final _educationController = TextEditingController();
  final _yearsController = TextEditingController();
  final _bioController = TextEditingController();
  final _weekdayRateController = TextEditingController();
  final _weekendRateController = TextEditingController();
  final _holidayRateController = TextEditingController();
  final _sub1MonthController = TextEditingController();
  final _sub3MonthsController = TextEditingController();
  final _sub6MonthsController = TextEditingController();

  bool _isLoading = true;
  bool _isSubmitting = false;
  bool _hasExisting = false;

  List<JobTypeSkillGroup> _jobTypeSkillGroups = const [JobTypeSkillGroup()];
  List<_AttachmentEntry> _attachments = [];
  bool _isUploadingAttachment = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // Formatter for decimal rate fields (allows digits and max 1 decimal point)
  final _decimalFormatter = r'^\d*\.?\d*';

  // Formatter for integer fields (digits only)
  final _digitsOnlyFormatter = r'^\d+$';

  Future<void> _loadData() async {
    final data = await ref
        .read(accountSettingsProviderViewModelProvider.notifier)
        .getProfessionalDetails();
    if (data != null && mounted) {
      final hydratedGroups = await hydrateJobTypeSkillGroups(
        data,
        (catId) => ref.read(categorySkillsProvider(catId).future),
      );
      if (!mounted) return;
      setState(() {
        _educationController.text = data.education ?? '';
        _yearsController.text = data.yearsOfExperience?.toString() ?? '';
        _bioController.text = data.bio ?? '';
        _weekdayRateController.text = data.ratePerHourWeekday?.toString() ?? '';
        _weekendRateController.text = data.ratePerHourWeekend?.toString() ?? '';
        _holidayRateController.text = data.ratePerHourHoliday?.toString() ?? '';
        _sub1MonthController.text =
            data.subscriptionRate1Month?.toString() ?? '';
        _sub3MonthsController.text =
            data.subscriptionRate3Months?.toString() ?? '';
        _sub6MonthsController.text =
            data.subscriptionRate6Months?.toString() ?? '';
        _jobTypeSkillGroups = hydratedGroups;
        _attachments = data.attachments
            .map((a) => _AttachmentEntry(url: a.url, sortOrder: a.sortOrder))
            .toList();
        _hasExisting = true;
      });
    }
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  void dispose() {
    _educationController.dispose();
    _yearsController.dispose();
    _bioController.dispose();
    _weekdayRateController.dispose();
    _weekendRateController.dispose();
    _holidayRateController.dispose();
    _sub1MonthController.dispose();
    _sub3MonthsController.dispose();
    _sub6MonthsController.dispose();
    super.dispose();
  }

  Future<void> _pickAttachment() async {
    final result = await FilePicker.pickFiles(
      type: FileType.image,
      withData: true,
      allowMultiple: false,
    );
    if (result == null || result.files.isEmpty) return;
    final file = result.files.first;
    if (file.bytes == null) return;
    if (!mounted) return;
    setState(() {
      _attachments.add(
        _AttachmentEntry(
          localBytes: file.bytes,
          localFileName: file.name,
          sortOrder: _attachments.length,
        ),
      );
    });
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    final extracted = extractCategoryAndSkillIds(_jobTypeSkillGroups);

    // 1. Validation Checks
    if (extracted.categoryIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select at least one Job Type."),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    if (extracted.skillIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select at least one Skill."),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final pendingItems = _attachments.where((a) => a.isPending).toList();
      if (pendingItems.isNotEmpty) {
        setState(() => _isUploadingAttachment = true);
        try {
          final rawFiles = pendingItems
              .map((a) => (bytes: a.localBytes!, fileName: a.localFileName!))
              .toList();
          final uploaded = await FileUploadHelper().uploadRawFiles(
            files: rawFiles,
            folder: StorageFolder.profile,
          );
          if (mounted) {
            setState(() {
              for (int i = 0; i < pendingItems.length; i++) {
                final idx = _attachments.indexOf(pendingItems[i]);
                if (idx != -1 && i < uploaded.length) {
                  _attachments[idx] = pendingItems[i].withUrl(
                    uploaded[i].blobUrl,
                  );
                }
              }
            });
          }
        } catch (e) {
          if (mounted) {
            setState(() => _isUploadingAttachment = false);

            String message = "Upload error: $e";
            try {
              if (e is DioException && e.response?.data != null) {
                message = e.response?.data['message'] ?? message;
              }
            } catch (_) {}

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
            );
          }
          return;
        }
        if (mounted) setState(() => _isUploadingAttachment = false);
      }

      final attachmentRequests = _attachments
          .where((a) => a.url != null)
          .map(
            (a) => ProfessionalDetailsAttachmentRequest(
              url: a.url!,
              sortOrder: a.sortOrder,
            ),
          )
          .toList();

      final categoryIds = extracted.categoryIds.isEmpty
          ? null
          : extracted.categoryIds;
      final skillIds = extracted.skillIds.isEmpty ? null : extracted.skillIds;

      final AsyncValue<void> result;
      if (_hasExisting) {
        result = await ref
            .read(accountSettingsProviderViewModelProvider.notifier)
            .updateProfessionalDetails(
              request: PatchProfessionalDetailsRequest(
                categoryIds: categoryIds,
                skillIds: skillIds,
                education: _educationController.text.isEmpty
                    ? null
                    : _educationController.text,
                yearsOfExperience: int.tryParse(_yearsController.text),
                bio: _bioController.text.isEmpty ? null : _bioController.text,
                ratePerHourWeekday: _weekdayRateController.text.isEmpty
                    ? null
                    : double.tryParse(_weekdayRateController.text),
                ratePerHourWeekend: _weekendRateController.text.isEmpty
                    ? null
                    : double.tryParse(_weekendRateController.text),
                ratePerHourHoliday: _holidayRateController.text.isEmpty
                    ? null
                    : double.tryParse(_holidayRateController.text),
                subscriptionRate1Month: _sub1MonthController.text.isEmpty
                    ? null
                    : double.tryParse(_sub1MonthController.text),
                subscriptionRate3Months: _sub3MonthsController.text.isEmpty
                    ? null
                    : double.tryParse(_sub3MonthsController.text),
                subscriptionRate6Months: _sub6MonthsController.text.isEmpty
                    ? null
                    : double.tryParse(_sub6MonthsController.text),
                attachments: attachmentRequests.isEmpty
                    ? null
                    : attachmentRequests,
              ),
            );
      } else {
        result = await ref
            .read(accountSettingsProviderViewModelProvider.notifier)
            .saveProfessionalDetails(
              request: PostProfessionalDetailsRequest(
                categoryIds: categoryIds,
                skillIds: skillIds,
                education: _educationController.text.isEmpty
                    ? null
                    : _educationController.text,
                yearsOfExperience: int.tryParse(_yearsController.text),
                bio: _bioController.text.isEmpty ? null : _bioController.text,
                ratePerHourWeekday: _weekdayRateController.text.isEmpty
                    ? null
                    : double.tryParse(_weekdayRateController.text),
                ratePerHourWeekend: _weekendRateController.text.isEmpty
                    ? null
                    : double.tryParse(_weekendRateController.text),
                ratePerHourHoliday: _holidayRateController.text.isEmpty
                    ? null
                    : double.tryParse(_holidayRateController.text),
                subscriptionRate1Month: _sub1MonthController.text.isEmpty
                    ? null
                    : double.tryParse(_sub1MonthController.text),
                subscriptionRate3Months: _sub3MonthsController.text.isEmpty
                    ? null
                    : double.tryParse(_sub3MonthsController.text),
                subscriptionRate6Months: _sub6MonthsController.text.isEmpty
                    ? null
                    : double.tryParse(_sub6MonthsController.text),
                attachments: attachmentRequests.isEmpty
                    ? null
                    : attachmentRequests,
              ),
            );
      }

      if (mounted) {
        if (result.hasError) {
          String msg = "Failed to save professional details.";
          try {
            final error = result.error;
            if (error is DioException && error.response?.data != null) {
              msg = error.response?.data['message'] ?? msg;
            } else if (error != null) {
              msg = error.toString();
            }
          } catch (_) {}

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(msg), backgroundColor: Colors.red),
          );
        } else {
          ref.read(providerCompletenessViewModelProvider.notifier).refresh();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Professional details saved successfully"),
            ),
          );
          setState(() => _hasExisting = true);
          _loadData();
        }
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Widget _buildFieldWrapper({required bool isMobile, required Widget child}) {
    return isMobile ? child : Expanded(child: child);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const _SectionCard(
        title: "Professional Details",
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final isMobile = LayoutUtils.isMobileOrTablet(context);

    return _SectionCard(
      title: "Professional Details",
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppDimens.md,
        children: [
          CustomInputBox(
            controller: _educationController,
            labelText: "Education",
            hintText: "e.g. Bachelor of Engineering",
            isEditMode: true,
            border: BorderSide(width: 1, color: AppColors.cardBorder),
          ),
          CustomInputBox(
            controller: _yearsController,
            labelText: "Years of Experience",
            hintText: "e.g. 5",
            isEditMode: true,
            regex: _digitsOnlyFormatter,
            border: BorderSide(width: 1, color: AppColors.cardBorder),
          ),
          // --- JOB TYPES & CATEGORY-SCOPED SKILLS ---
          JobTypeSkillsSection(
            groups: _jobTypeSkillGroups,
            onChanged: (updated) =>
                setState(() => _jobTypeSkillGroups = updated),
          ),
          CustomInputBox(
            controller: _bioController,
            labelText: "Bio",
            hintText: "Describe your services...",
            isEditMode: true,
            maxLines: 4,
            border: BorderSide(width: 1, color: AppColors.cardBorder),
          ),
          const _SubSectionLabel(label: "Hourly Rates"),
          Flex(
            direction: isMobile ? Axis.vertical : Axis.horizontal,
            spacing: AppDimens.smMd,
            children: [
              _buildFieldWrapper(
                isMobile: isMobile,
                child: CustomInputBox(
                  controller: _weekdayRateController,
                  labelText: "Per hour daily rate (weekday)",
                  hintText: "\$0.00",
                  isEditMode: true,
                  regex: _decimalFormatter,
                  border: BorderSide(width: 1, color: AppColors.cardBorder),
                ),
              ),
              _buildFieldWrapper(
                isMobile: isMobile,
                child: CustomInputBox(
                  controller: _weekendRateController,
                  labelText: "Per hour daily rate (weekend)",
                  hintText: "\$0.00",
                  isEditMode: true,
                  regex: _decimalFormatter,
                  border: BorderSide(width: 1, color: AppColors.cardBorder),
                ),
              ),
              _buildFieldWrapper(
                isMobile: isMobile,
                child: CustomInputBox(
                  controller: _holidayRateController,
                  labelText: "Per hour daily rate (holiday)",
                  hintText: "\$0.00",
                  isEditMode: true,
                  regex: _decimalFormatter,
                  border: BorderSide(width: 1, color: AppColors.cardBorder),
                ),
              ),
            ],
          ),
          const _SubSectionLabel(label: "Subscription Rates"),
          Flex(
            direction: isMobile ? Axis.vertical : Axis.horizontal,
            spacing: AppDimens.smMd,
            children: [
              _buildFieldWrapper(
                isMobile: isMobile,
                child: CustomInputBox(
                  controller: _sub1MonthController,
                  labelText: "Subscription rate (1 Month)",
                  hintText: "\$0.00",
                  isEditMode: true,
                  regex: _decimalFormatter,
                  border: BorderSide(width: 1, color: AppColors.cardBorder),
                ),
              ),
              _buildFieldWrapper(
                isMobile: isMobile,
                child: CustomInputBox(
                  controller: _sub3MonthsController,
                  labelText: "Subscription rate (3 Months)",
                  hintText: "\$0.00",
                  isEditMode: true,
                  regex: _decimalFormatter,
                  border: BorderSide(width: 1, color: AppColors.cardBorder),
                ),
              ),
              _buildFieldWrapper(
                isMobile: isMobile,
                child: CustomInputBox(
                  controller: _sub6MonthsController,
                  labelText: "Subscription rate (6 Months)",
                  hintText: "\$0.00",
                  isEditMode: true,
                  regex: _decimalFormatter,
                  border: BorderSide(width: 1, color: AppColors.cardBorder),
                ),
              ),
            ],
          ),
          const _SubSectionLabel(label: "Portfolio / Attachments"),
          _AttachmentsGrid(
            attachments: _attachments,
            isUploading: _isUploadingAttachment,
            onAdd: _pickAttachment,
            onRemove: (index) => setState(() => _attachments.removeAt(index)),
          ),
          Flex(
            direction: isMobile ? Axis.vertical : Axis.horizontal,
            children: [
              PrimaryButton(
                width: isMobile ? double.infinity : 200,
                height: 50,
                label: _hasExisting ? "Update" : "Save",
                isLoading: _isSubmitting,
                onPressed: widget.isProfileComplete ? _submit : () {},
                color: widget.isProfileComplete
                    ? AppColors.primary
                    : AppColors.textGrey100,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Attachments grid widget
// ---------------------------------------------------------------------------
class _AttachmentsGrid extends StatelessWidget {
  final List<_AttachmentEntry> attachments;
  final bool isUploading;
  final VoidCallback onAdd;
  final void Function(int index) onRemove;

  const _AttachmentsGrid({
    required this.attachments,
    required this.isUploading,
    required this.onAdd,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppDimens.sm,
      runSpacing: AppDimens.sm,
      children: [
        ...attachments.asMap().entries.map(
          (entry) => Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                child: entry.value.localBytes != null
                    ? Image.memory(
                        entry.value.localBytes!,
                        width: 90,
                        height: 90,
                        fit: BoxFit.cover,
                      )
                    : Image.network(
                        entry.value.url ?? '',
                        width: 90,
                        height: 90,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 90,
                          height: 90,
                          color: AppColors.cardBorder,
                          child: const Icon(Icons.broken_image),
                        ),
                      ),
              ),
              if (entry.value.isPending)
                Positioned(
                  bottom: 4,
                  left: 4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      'Pending',
                      style: TextStyle(color: Colors.white, fontSize: 9),
                    ),
                  ),
                ),
              Positioned(
                top: 2,
                right: 2,
                child: GestureDetector(
                  onTap: () => onRemove(entry.key),
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    padding: const EdgeInsets.all(2),
                    child: const Icon(
                      Icons.close,
                      size: 14,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: isUploading ? null : onAdd,
          child: Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.cardBorder),
              borderRadius: BorderRadius.circular(AppDimens.radiusSm),
              color: AppColors.primaryLight,
            ),
            child: isUploading
                ? const Center(
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : const Icon(Icons.add, color: AppColors.primary),
          ),
        ),
      ],
    );
  }
}

class _SubSectionLabel extends StatelessWidget {
  final String label;

  const _SubSectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: AppDimens.fontMd,
        color: AppColors.textPrimary,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 3. Add Employee
// ---------------------------------------------------------------------------
class _AddEmployeeSection extends ConsumerStatefulWidget {
  final bool isProfileComplete;
  const _AddEmployeeSection({required this.isProfileComplete});

  @override
  ConsumerState<_AddEmployeeSection> createState() =>
      _AddEmployeeSectionState();
}

class _AddEmployeeSectionState extends ConsumerState<_AddEmployeeSection> {
  List<GetEmployeeResponseData> _employees = [];
  bool _isLoading = true;
  final List<Key> _newFormKeys = [];

  @override
  void initState() {
    super.initState();
    _loadEmployees();
  }

  Future<void> _loadEmployees() async {
    final result = await ref
        .read(accountSettingsProviderViewModelProvider.notifier)
        .getEmployees();
    if (mounted) {
      setState(() {
        _employees = result ?? [];
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const _SectionCard(
        title: "Add Employee",
        child: Center(child: CircularProgressIndicator()),
      );
    }
    final isMobile = LayoutUtils.isMobileOrTablet(context);

    return _SectionCard(
      title: "Add Employee",
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ..._employees.map(
            (emp) => Padding(
              padding: const EdgeInsets.only(bottom: AppDimens.md),
              child: _EmployeeForm(
                employee: emp,
                isEditMode: true,
                onSaved: _loadEmployees,
                isProfileCompletion: widget.isProfileComplete,
              ),
            ),
          ),
          ..._newFormKeys.map(
            (key) => Padding(
              padding: const EdgeInsets.only(bottom: AppDimens.md),
              child: _EmployeeForm(
                key: key,
                isEditMode: false,
                onSaved: () {
                  setState(() => _newFormKeys.remove(key));
                  _loadEmployees();
                },
                onCancel: () {
                  setState(() => _newFormKeys.remove(key));
                },
                isProfileCompletion: widget.isProfileComplete,
              ),
            ),
          ),
          Flex(
            direction: isMobile ? Axis.vertical : Axis.horizontal,
            children: [
              PrimaryButton(
                width: isMobile ? double.infinity : 180,
                height: 45,
                isOutlined: true,
                label: "Add Employee",
                prefixIcon: Icons.add,
                onPressed: () => setState(() => _newFormKeys.add(UniqueKey())),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmployeeForm extends ConsumerStatefulWidget {
  final GetEmployeeResponseData? employee;
  final bool isEditMode;
  final VoidCallback onSaved;
  final VoidCallback? onCancel;
  final bool isProfileCompletion;

  const _EmployeeForm({
    super.key,
    this.employee,
    required this.isEditMode,
    required this.onSaved,
    required this.isProfileCompletion,
    this.onCancel,
  });

  @override
  ConsumerState<_EmployeeForm> createState() => _EmployeeFormState();
}

class _EmployeeFormState extends ConsumerState<_EmployeeForm> {
  final _nameController = TextEditingController();
  final _designationController = TextEditingController();
  String? _avatarUrl;
  bool _isUploadingAvatar = false;
  bool _isSubmitting = false;
  bool _isDeleting = false;

  String? _nameError;
  String? _designationError;

  @override
  void initState() {
    super.initState();
    if (widget.employee != null) {
      _nameController.text = widget.employee!.name ?? '';
      _designationController.text = widget.employee!.designation ?? '';
      _avatarUrl = widget.employee!.avatarUrl;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _designationController.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    setState(() => _isUploadingAvatar = true);
    try {
      final uploaded = await FileUploadHelper().pickAndUploadSingleFile(
        folder: StorageFolder.profile,
        type: FileType.image,
      );
      if (uploaded != null && mounted) {
        setState(() => _avatarUrl = uploaded.blobUrl);
      }
    } on DioException catch (e) {
      String message = e.response?.data['message'] ?? "Something went wrong";
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
      );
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

  Future<void> _submit() async {
    if (_isSubmitting || _isDeleting) return;
    setState(() {
      _nameError = Validators.name(_nameController.text);
      _designationError = _designationController.text.isEmpty
          ? "Required"
          : null;
    });
    if (_nameError != null || _designationError != null) return;

    setState(() => _isSubmitting = true);
    try {
      AsyncValue<void> result;
      if (widget.isEditMode) {
        result = await ref
            .read(accountSettingsProviderViewModelProvider.notifier)
            .updateEmployee(
              request: PatchEmployeeRequest(
                id: widget.employee!.id,
                name: _nameController.text,
                designation: _designationController.text,
                avatarUrl: _avatarUrl,
              ),
            );
      } else {
        result = await ref
            .read(accountSettingsProviderViewModelProvider.notifier)
            .createEmployee(
              request: PostEmployeeRequest(
                name: _nameController.text,
                designation: _designationController.text,
                avatarUrl: _avatarUrl,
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
          ref.read(providerCompletenessViewModelProvider.notifier).refresh();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Employee saved successfully")),
          );
          widget.onSaved();
        }
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _delete() async {
    if (widget.employee == null || _isSubmitting || _isDeleting) return;
    setState(() => _isDeleting = true);
    try {
      final result = await ref
          .read(accountSettingsProviderViewModelProvider.notifier)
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
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text("Employee removed")));
          widget.onSaved();
        }
      }
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = LayoutUtils.isMobileOrTablet(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppDimens.sm,
      children: [
        Flex(
          direction: isMobile ? Axis.vertical : Axis.horizontal,
          spacing: AppDimens.sm,
          crossAxisAlignment: isMobile
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: _isUploadingAvatar ? null : _pickAvatar,
              child: Stack(
                children: [
                  ProfilePic(
                    imageUrl: _avatarUrl ?? '',
                    placeholder: _nameController.text,
                    imageCircular: true,
                    width: 52,
                    height: 52,
                  ),
                  if (_isUploadingAvatar)
                    const Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.black38,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: SizedBox(
                            width: 16,
                            height: 16,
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
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.camera_alt_outlined,
                          color: Colors.white,
                          size: 11,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (isMobile)
              CustomInputBox(
                controller: _nameController,
                labelText: "Name",
                hintText: "Enter name",
                isEditMode: true,
                isRequired: true,
                errorText: _nameError,
                onChanged: (_) => setState(() => _nameError = null),
                border: BorderSide(width: 1, color: AppColors.cardBorder),
              )
            else
              Expanded(
                child: CustomInputBox(
                  controller: _nameController,
                  labelText: "Name",
                  hintText: "Enter name",
                  isEditMode: true,
                  isRequired: true,
                  errorText: _nameError,
                  onChanged: (_) => setState(() => _nameError = null),
                  border: BorderSide(width: 1, color: AppColors.cardBorder),
                ),
              ),
          ],
        ),
        CustomInputBox(
          controller: _designationController,
          labelText: "Designation",
          hintText: "Enter designation",
          isEditMode: true,
          isRequired: true,
          errorText: _designationError,
          onChanged: (_) => setState(() => _designationError = null),
          border: BorderSide(width: 1, color: AppColors.cardBorder),
        ),
        Flex(
          direction: isMobile ? Axis.vertical : Axis.horizontal,
          spacing: AppDimens.sm,
          children: [
            PrimaryButton(
              width: isMobile ? double.infinity : 120,
              height: 40,
              label: widget.isEditMode ? "Update" : "Save",
              isLoading: _isSubmitting,
              onPressed: widget.isProfileCompletion && !_isDeleting
                  ? _submit
                  : () {},
              color: widget.isProfileCompletion
                  ? AppColors.primary
                  : AppColors.textGrey100,
            ),
            PrimaryButton(
              width: isMobile ? double.infinity : 120,
              height: 40,
              isOutlined: true,
              label: widget.isEditMode ? "Remove" : "Cancel",
              isLoading: _isDeleting,
              onPressed: widget.isProfileCompletion && !_isSubmitting
                  ? (widget.isEditMode
                        ? _delete
                        : (widget.onCancel ?? () {}))
                  : () {},
              color: widget.isProfileCompletion
                  ? AppColors.primary
                  : AppColors.textGrey100,
            ),
          ],
        ),
        const Divider(),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 4. Work Info
// ---------------------------------------------------------------------------
class _WorkInfoSection extends ConsumerStatefulWidget {
  final bool isProfileComplete;
  const _WorkInfoSection({required this.isProfileComplete});

  @override
  ConsumerState<_WorkInfoSection> createState() => _WorkInfoSectionState();
}

class _WorkInfoSectionState extends ConsumerState<_WorkInfoSection> {
  final _businessNameController = TextEditingController();
  final _abnController = TextEditingController();
  final _acnController = TextEditingController();

  bool _isLoading = true;
  bool _isSubmitting = false;
  bool _hasExisting = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final data = await ref
        .read(accountSettingsProviderViewModelProvider.notifier)
        .getWorkInfo();
    if (data != null && mounted) {
      setState(() {
        _businessNameController.text = data.businessName ?? '';
        _abnController.text = data.abn ?? '';
        _acnController.text = data.acn ?? '';
        _hasExisting = true;
      });
    }
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  void dispose() {
    _businessNameController.dispose();
    _abnController.dispose();
    _acnController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);
    try {
      AsyncValue<void> result;
      if (_hasExisting) {
        result = await ref
            .read(accountSettingsProviderViewModelProvider.notifier)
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
            .read(accountSettingsProviderViewModelProvider.notifier)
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
          ref.read(providerCompletenessViewModelProvider.notifier).refresh();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Work info saved successfully")),
          );
          setState(() => _hasExisting = true);
          _loadData();
        }
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const _SectionCard(
        title: "Work Info",
        child: Center(child: CircularProgressIndicator()),
      );
    }
    final isMobile = LayoutUtils.isMobileOrTablet(context);

    return _SectionCard(
      title: "Work Info",
      child: Column(
        spacing: AppDimens.md,
        children: [
          CustomInputBox(
            controller: _businessNameController,
            labelText: "Company Name",
            hintText: "Your Company",
            isEditMode: true,
            isRequired: true,
            border: BorderSide(width: 1, color: AppColors.cardBorder),
          ),
          CustomInputBox(
            controller: _abnController,
            labelText: "Australian Business Number (ABN)",
            hintText: "e.g. 12345678901",
            isEditMode: true,
            isRequired: true,
            border: BorderSide(width: 1, color: AppColors.cardBorder),
          ),
          CustomInputBox(
            controller: _acnController,
            labelText: "Australian Company Number (ACN)",
            hintText: "e.g. 101234567",
            isEditMode: true,
            border: BorderSide(width: 1, color: AppColors.cardBorder),
          ),
          Flex(
            direction: isMobile ? Axis.vertical : Axis.horizontal,
            children: [
              PrimaryButton(
                width: isMobile ? double.infinity : 200,
                height: 50,
                label: _hasExisting ? "Update" : "Save",
                isLoading: _isSubmitting,
                onPressed: widget.isProfileComplete ? _submit : () {},
                color: widget.isProfileComplete
                    ? AppColors.primary
                    : AppColors.textGrey100,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
