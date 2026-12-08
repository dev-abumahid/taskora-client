import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/validators.dart';
import 'package:service_marketplace_au_frontend/features/common/completeness/viewmodel/profile_provider_completeness_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/job_type_skill_group.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/patch_professional_details/patch_professional_details_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/post_professional_details/post_professional_details_request.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/view/widgets/job_type_skills_section.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/viewmodel/account_settings_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/viewmodel/skills_provider.dart';
import 'package:service_marketplace_au_frontend/features/provider/provider_profile/view/mobile/widget/incomplete_profile_banner.dart';
import 'package:service_marketplace_au_frontend/features/seeker/home/viewmodel/profile_completeness_view_model.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/multi_image_picker.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/text_forms/primary_text_form_field.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';
import 'package:service_marketplace_au_frontend/core/utils/file_upload_helper.dart';
import 'package:service_marketplace_au_frontend/features/storage/model/storage_folder.dart';
import 'package:flutter/services.dart';

class ProfessionalDetailsTabView extends ConsumerStatefulWidget {
  final bool isProfileComplete;
  const ProfessionalDetailsTabView({
    super.key,
    required this.isProfileComplete,
  });

  @override
  ConsumerState<ProfessionalDetailsTabView> createState() =>
      _ProfessionalDetailsTabViewState();
}

class _ProfessionalDetailsTabViewState
    extends ConsumerState<ProfessionalDetailsTabView> {
  final _formKey = GlobalKey<FormState>();
  final _educationController = TextEditingController();
  final _yearsController = TextEditingController();
  final _bioController = TextEditingController();
  final _weekdayRateController = TextEditingController();
  final _weekendRateController = TextEditingController();
  final _holidayRateController = TextEditingController();
  final _sub1MonthController = TextEditingController();
  final _sub3MonthsController = TextEditingController();
  final _sub6MonthsController = TextEditingController();

  final _isInitialLoading = ValueNotifier<bool>(true);
  final _isSaving = ValueNotifier<bool>(false);
  final _jobTypeSkillGroupsNotifier = ValueNotifier<List<JobTypeSkillGroup>>(
    const [JobTypeSkillGroup()],
  );
  final _pickerImagesNotifier = ValueNotifier<List<MultiImagePickerItem>>([]);

  bool _hasExisting = false;

  // Formatter for decimal rate fields (allows digits and max 1 decimal point)
  final _decimalFormatter = [
    FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
  ];

  // Formatter for integer fields (digits only)
  final _digitsOnlyFormatter = [FilteringTextInputFormatter.digitsOnly];

  Future<void> _loadData() async {
    final data = await ref
        .read(accountSettingsViewModelProvider.notifier)
        .getProfessionalDetails();
    if (data != null && mounted) {
      final hydratedGroups = await hydrateJobTypeSkillGroups(
        data,
        (catId) => ref.read(categorySkillsProvider(catId).future),
      );
      if (!mounted) return;
      _educationController.text = data.education ?? '';
      _yearsController.text = data.yearsOfExperience?.toString() ?? '';
      _bioController.text = data.bio ?? '';
      _weekdayRateController.text = data.ratePerHourWeekday?.toString() ?? '';
      _weekendRateController.text = data.ratePerHourWeekend?.toString() ?? '';
      _holidayRateController.text = data.ratePerHourHoliday?.toString() ?? '';
      _sub1MonthController.text = data.subscriptionRate1Month?.toString() ?? '';
      _sub3MonthsController.text =
          data.subscriptionRate3Months?.toString() ?? '';
      _sub6MonthsController.text =
          data.subscriptionRate6Months?.toString() ?? '';

      _jobTypeSkillGroupsNotifier.value = hydratedGroups;

      _pickerImagesNotifier.value = data.attachments
          .map((a) => MultiImagePickerItem(url: a.url))
          .toList();
      _hasExisting = true;
    }
    _isInitialLoading.value = false;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final extracted = extractCategoryAndSkillIds(
      _jobTypeSkillGroupsNotifier.value,
    );

    if (extracted.categoryIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Job Type is required"),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (extracted.skillIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select at least one Skill"),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    _isSaving.value = true;

    try {
      // Upload local images first
      List<ProfessionalDetailsAttachmentRequest> attachmentRequests = [];
      final images = _pickerImagesNotifier.value;
      final localImages = images.where((img) => img.isLocal).toList();
      final remoteImages = images.where((img) => img.isRemote).toList();

      for (int i = 0; i < remoteImages.length; i++) {
        attachmentRequests.add(
          ProfessionalDetailsAttachmentRequest(
            url: remoteImages[i].url!,
            sortOrder: i,
          ),
        );
      }

      if (localImages.isNotEmpty) {
        final rawFiles = localImages
            .map((img) => (bytes: img.bytes!, fileName: img.fileName!))
            .toList();
        final uploaded = await FileUploadHelper().uploadRawFiles(
          files: rawFiles,
          folder: StorageFolder.profile,
        );

        for (int i = 0; i < uploaded.length; i++) {
          attachmentRequests.add(
            ProfessionalDetailsAttachmentRequest(
              url: uploaded[i].blobUrl,
              sortOrder: remoteImages.length + i,
            ),
          );
        }
      }

      final categoryIds = extracted.categoryIds;
      final skillIds = extracted.skillIds;
      final request = PatchProfessionalDetailsRequest(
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
        attachments: attachmentRequests.isEmpty ? null : attachmentRequests,
      );

      final AsyncValue<void> result;
      if (_hasExisting) {
        result = await ref
            .read(accountSettingsViewModelProvider.notifier)
            .updateProfessionalDetails(request: request);
      } else {
        result = await ref
            .read(accountSettingsViewModelProvider.notifier)
            .saveProfessionalDetails(
              request: PostProfessionalDetailsRequest(
                categoryIds: request.categoryIds,
                skillIds: request.skillIds,
                education: request.education,
                yearsOfExperience: request.yearsOfExperience,
                bio: request.bio,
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
                attachments: request.attachments,
              ),
            );
      }

      if (mounted) {
        if (result.hasError) {
          String message = "Something went wrong";
          try {
            final error = result.error;
            if (error is DioException && error.response?.data != null) {
              message = error.response?.data['message'] ?? message;
            } else if (error != null) {
              message = error.toString();
            }
          } catch (_) {}

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(message), backgroundColor: AppColors.error),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Professional details saved")),
          );
          await _loadData();
        }
      }
    } on DioException catch (err) {
      final msg =
          err.response?.data?['message'] ??
          err.message ??
          "Something went wrong";
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), backgroundColor: AppColors.error),
      );
    } finally {
      if (mounted) _isSaving.value = false;
    }
  }

  @override
  void initState() {
    super.initState();
    _loadData();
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
    _isInitialLoading.dispose();
    _isSaving.dispose();
    _jobTypeSkillGroupsNotifier.dispose();
    _pickerImagesNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: _isInitialLoading,
      builder: (context, isLoading, child) {
        if (isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        return Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppDimens.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppDimens.md,
              children: [
                IncompleteProfileBanner(
                  isProfileCompleted: widget.isProfileComplete,
                ),
                PrimaryTextFormField(
                  controller: _yearsController,
                  label: "Years Of Experience",
                  hint: "03",
                  keyboardType: TextInputType.number,
                  inputFormatters: _digitsOnlyFormatter,
                ),
                ValueListenableBuilder<List<JobTypeSkillGroup>>(
                  valueListenable: _jobTypeSkillGroupsNotifier,
                  builder: (context, groups, _) {
                    return JobTypeSkillsSection(
                      groups: groups,
                      isMobileStyle: true,
                      onChanged: (updated) =>
                          _jobTypeSkillGroupsNotifier.value = updated,
                    );
                  },
                ),

                PrimaryTextFormField(
                  controller: _weekdayRateController,
                  label: "Per hour daily rate (weekday)",
                  hint: "0.00",
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: _decimalFormatter,
                ),
                PrimaryTextFormField(
                  controller: _weekendRateController,
                  label: "Per hour daily rate (weekend)",
                  hint: "0.00",
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: _decimalFormatter,
                ),
                PrimaryTextFormField(
                  controller: _holidayRateController,
                  label: "Per hour daily rate (holiday)",
                  hint: "0.00",
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: _decimalFormatter,
                ),
                PrimaryTextFormField(
                  controller: _sub1MonthController,
                  label: "Subscription rate (1 Month)",
                  hint: "0.00",
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: _decimalFormatter,
                ),
                PrimaryTextFormField(
                  controller: _sub3MonthsController,
                  label: "Subscription rate (3 Months)",
                  hint: "0.00",
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: _decimalFormatter,
                ),
                PrimaryTextFormField(
                  controller: _sub6MonthsController,
                  label: "Subscription rate (6 Months)",
                  hint: "0.00",
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: _decimalFormatter,
                ),

                PrimaryTextFormField(
                  controller: _bioController,
                  label: "Bio",
                  hint: "write a bio...",
                  maxLines: 4,
                  minLines: 4,
                  keyboardType: TextInputType.multiline,
                ),
                ValueListenableBuilder<List<MultiImagePickerItem>>(
                  valueListenable: _pickerImagesNotifier,
                  builder: (context, pickerImages, _) {
                    return MultiImagePicker(
                      label:
                          "Upload any photos or experience or skills to showcase",
                      initialImageUrls: pickerImages
                          .where((e) => e.isRemote)
                          .map((e) => e.url!)
                          .toList(),
                      onChanged: (images) {
                        _pickerImagesNotifier.value = images;
                      },
                    );
                  },
                ),
                const SizedBox(height: AppDimens.md),
                ValueListenableBuilder<bool>(
                  valueListenable: _isSaving,
                  builder: (context, isSaving, _) {
                    return PrimaryButton(
                      label: "Save",
                      isLoading: isSaving,
                      onPressed: widget.isProfileComplete ? _submit : () {},
                      color: widget.isProfileComplete
                          ? AppColors.primary
                          : AppColors.textGrey100,
                      width: double.infinity,
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
