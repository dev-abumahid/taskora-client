import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../../app/theme/app_colors.dart';
import '../../../../../../app/theme/app_dimens.dart';
import '../../../../../../core/extensions/time_of_day_extension.dart';
import '../../../../../../core/extensions/time_parsing.dart';
import '../../../../../../core/services/task_draft_service.dart';
import '../../../../../../core/utils/file_upload_helper.dart';
import '../../../../../../core/utils/validators.dart';
import '../../../../../../shared/constants/dropdown_data.dart';
import '../../../../../../shared/widgets/ai_category_picker.dart';
import '../../../../../../shared/widgets/custom_text_field.dart';
import '../../../../../../shared/widgets/primary_button.dart';
import '../../../../../landing/model/category_model.dart';
import '../../../../../storage/model/storage_folder.dart';
import '../../../../post_task/model/create_job_request.dart';
import '../../../../post_task/viewmodel/ai_analysis_provider.dart';
import '../../../../post_task/viewmodel/post_task_provider.dart';

class CreateServiceScreen extends ConsumerStatefulWidget {
  const CreateServiceScreen({super.key, this.selectedCategory});

  final CategoryItemModel? selectedCategory;

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _CreateServiceState();
}

class _CreateServiceState extends ConsumerState<CreateServiceScreen> {
  final _formKey = GlobalKey<FormState>();

  final _serviceTitleCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();

  final _startDateCtrl = TextEditingController();
  final _endDateCtrl = TextEditingController();

  final _startTimeCtrl = TextEditingController();
  final _endTimeCtrl = TextEditingController();

  final _budgetCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();

  final _totalHoursCtrl = TextEditingController();

  CategoryItemModel? _selectedCategory;

  String _selectedDuration = durationValues.first;
  String _selectedTimeMode = timeModeValues.first;
  String _selectedFrequency = frequencyValues.first;

  String _selectedTotalHoursPeriod = periodValues.first;
  String _selectedWeeklyBudgetPeriod = periodValues.first;

  final List<String> _selectedDays = <String>[];

  final _selectedPhotos = <JobPhotoRequest>[];

  /// ================================================
  /// |
  /// |
  /// |
  /// ================================================

  bool get isMultipleTask => _selectedDuration != durationValues.first;

  bool get isFlexibleTime => _selectedTimeMode == timeModeValues.first;

  bool get isDailyFrequency => _selectedFrequency == frequencyValues.first;

  @override
  void initState() {
    super.initState();

    if (widget.selectedCategory != null) {
      _selectedCategory = widget.selectedCategory;
      log('Selected category: ${widget.selectedCategory!.level}');
    }
    _restoreDraft();
  }

  Future<void> _restoreDraft() async {
    final draft = await TaskDraftService.getLocalDraft();
    if (draft == null || !mounted) return;

    try {
      _serviceTitleCtrl.text = draft['title'] as String? ?? '';
      _descriptionCtrl.text = draft['description'] as String? ?? '';
      _locationCtrl.text = draft['location'] as String? ?? '';
      _budgetCtrl.text = draft['budget'] as String? ?? '';
      _totalHoursCtrl.text = draft['totalHours'] as String? ?? '';

      final duration = draft['serviceDuration'] as String?;
      if (duration != null && durationValues.contains(duration)) {
        _selectedDuration = duration;
      }
      final timeMode = draft['timeMode'] as String?;
      if (timeMode != null && timeModeValues.contains(timeMode)) {
        _selectedTimeMode = timeMode;
      }
      final frequency = draft['frequency'] as String?;
      if (frequency != null && frequencyValues.contains(frequency)) {
        _selectedFrequency = frequency;
      }
      final budgetPeriod = draft['budgetPeriod'] as String?;
      if (budgetPeriod != null && periodValues.contains(budgetPeriod)) {
        _selectedWeeklyBudgetPeriod = budgetPeriod;
      }
      final totalHoursPeriod = draft['totalHoursPeriod'] as String?;
      if (totalHoursPeriod != null && periodValues.contains(totalHoursPeriod)) {
        _selectedTotalHoursPeriod = totalHoursPeriod;
      }

      _selectedDays.clear();
      for (final item in (draft['selectedDays'] as List<dynamic>? ?? [])) {
        if (item is int && item >= 0 && item < dayValues.length) {
          _selectedDays.add(dayValues[item]);
        } else if (item is String && dayValues.contains(item)) {
          _selectedDays.add(item);
        }
      }

      final startDateRaw = draft['startDate'] as String?;
      final startDt = startDateRaw == null ? null : DateTime.tryParse(startDateRaw);
      if (startDt != null) {
        _startDateCtrl.text = startDt.toIso8601String().substring(0, 10);
      }

      final endDateRaw = draft['endDate'] as String?;
      final endDt = endDateRaw == null ? null : DateTime.tryParse(endDateRaw);
      if (endDt != null) {
        _endDateCtrl.text = endDt.toIso8601String().substring(0, 10);
      }

      final startTimeRaw = draft['startTime'] as String?;
      final startTimeDt =
          startTimeRaw == null ? null : DateTime.tryParse(startTimeRaw);
      if (startTimeDt != null) {
        _startTimeCtrl.text = TimeOfDay.fromDateTime(startTimeDt).format12Hour();
      }

      final endTimeRaw = draft['endTime'] as String?;
      final endTimeDt =
          endTimeRaw == null ? null : DateTime.tryParse(endTimeRaw);
      if (endTimeDt != null) {
        _endTimeCtrl.text = TimeOfDay.fromDateTime(endTimeDt).format12Hour();
      }

      final categoryId = draft['categoryId'] as String?;
      final categoryName = draft['categoryName'] as String?;
      if (categoryId != null && categoryName != null) {
        _selectedCategory = CategoryItemModel(
          value: categoryId,
          level: categoryName,
        );
      }

      _selectedPhotos
        ..clear()
        ..addAll(
          (draft['photos'] as List<dynamic>? ?? []).map((photo) {
            final item = photo as Map<String, dynamic>;
            final encodedBytes = item['previewBytes'] as String?;
            return JobPhotoRequest(
              fileUrl: item['fileUrl'] as String? ?? '',
              sortOrder: item['sortOrder'] as int? ?? 0,
              fileName: item['fileName'] as String?,
              previewBytes: encodedBytes == null
                  ? null
                  : base64Decode(encodedBytes),
            );
          }),
        );

      if (mounted) setState(() {});
    } catch (_) {
      await TaskDraftService.clearLocalDraft();
    }
  }

  @override
  Widget build(BuildContext context) {
    final aiState = ref.watch(aiAnalysisProvider);
    final serviceState = ref.watch(postTaskProvider);

    ref.listen(aiAnalysisProvider, (prev, next) {
      if (next.selected != null && prev?.selected != next.selected) {
        if (_selectedCategory != null) {
          setState(() => _selectedCategory = null);
        }
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text('Request for Service'),
        leading: InkWell(
          child: Icon(Icons.arrow_back_ios_new_rounded),
          onTap: () => context.pop(),
        ),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.max,
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                // ── Service Title ────────────────────────────────────────
                FieldLabel(label: 'Service Title', isRequired: true),
                const SizedBox(height: AppDimens.smMd),
                CustomTextField(
                  controller: _serviceTitleCtrl,
                  hint: 'Enter title',
                  keyboardType: TextInputType.text,
                  validator: (v) => Validators.field(
                    v,
                    name: 'Service title',
                    maxLength: 160,
                  ),
                  maxCharacters: 160,
                ),

                const SizedBox(height: AppDimens.md),

                // ── Description ────────────────────────────────────────
                FieldLabel(label: 'Description', isRequired: true),
                const SizedBox(height: AppDimens.smMd),
                CustomTextField(
                  controller: _descriptionCtrl,
                  hint: 'Enter description',
                  keyboardType: TextInputType.text,
                  maxLines: 3,
                  minLines: 3,
                  validator: (v) =>
                      Validators.field(v, name: 'Description', maxLength: 2000),
                  maxCharacters: 2000,
                ),

                const SizedBox(height: AppDimens.md),

                // ── Category ────────────────────────────────────────
                FieldLabel(label: 'Category', isRequired: true),
                const SizedBox(height: AppDimens.smMd),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    AiSuggestionPicker(
                      isLoading: aiState.status == AiAnalysisStatus.loading,
                      hasResults: aiState.hasResults,
                      onTap: _onAiIconTap,
                      categories: aiState.categories,
                      selectedId: aiState.selected?.id,
                      onSelect: (cat) {
                        ref
                            .read(aiAnalysisProvider.notifier)
                            .selectCategory(cat);
                        if (_selectedCategory != null) {
                          setState(() => _selectedCategory = null);
                        }
                      },
                    ),
                    const SizedBox(width: AppDimens.md),
                    Expanded(
                      child: AiCategorySelectorField(
                        aiSuggestions: aiState.categories,
                        selectedAi: aiState.selected,
                        selectedBackend: _selectedCategory,
                        onAiSelected: (cat) {
                          ref
                              .read(aiAnalysisProvider.notifier)
                              .selectCategory(cat);
                          if (_selectedCategory != null) {
                            setState(() => _selectedCategory = null);
                          }
                        },
                        onBackendSelected: (cat) {
                          ref
                              .read(aiAnalysisProvider.notifier)
                              .clearSelection();
                          setState(() => _selectedCategory = cat);
                        },
                      ),
                    ),
                  ],
                ),
                AiCategoryHelperHint(aiState: aiState),

                const SizedBox(height: AppDimens.md),

                // ── Service Duration ────────────────────────────────────────
                FieldLabel(label: 'Service Duration', isRequired: true),
                const SizedBox(height: AppDimens.smMd),
                _StyledDropdown(
                  options: durationOptions,
                  values: durationValues,
                  value: _selectedDuration,
                  onChanged: (v) {
                    _selectedDuration = v;

                    if (isMultipleTask) _endDateCtrl.clear();

                    setState(() {});
                  },
                ),

                const SizedBox(height: AppDimens.md),

                // ── Start Date ────────────────────────────────────────
                FieldLabel(label: 'Start Date', isRequired: true),
                const SizedBox(height: AppDimens.smMd),
                CustomTextField(
                  controller: _startDateCtrl,
                  hint: 'Start date',
                  keyboardType: TextInputType.datetime,
                  readOnly: true,
                  suffixIcon: Icon(Icons.calendar_month_outlined),
                  onTap: () async {
                    final picked = await _showDatePicker(context);

                    if (picked != null) {
                      final date = picked.toIso8601String().substring(0, 10);
                      setState(() => _startDateCtrl.text = date);
                    }
                  },
                  validator: (v) => Validators.field(v, name: 'Start Date'),
                ),

                const SizedBox(height: AppDimens.md),

                // ── End Date ────────────────────────────────────────
                if (isMultipleTask) ...[
                  FieldLabel(label: 'End Date', isRequired: true),
                  const SizedBox(height: AppDimens.smMd),
                  CustomTextField(
                    controller: _endDateCtrl,
                    hint: 'End date',
                    keyboardType: TextInputType.datetime,
                    readOnly: true,
                    suffixIcon: Icon(Icons.calendar_month_outlined),
                    onTap: () async {
                      final picked = await _showDatePicker(context);

                      if (picked != null) {
                        final date = picked.toIso8601String().substring(0, 10);
                        setState(() => _endDateCtrl.text = date);
                      }
                    },
                    validator: (v) => Validators.field(v, name: 'End Date'),
                  ),

                  const SizedBox(height: AppDimens.md),
                ],

                // ── Select Time ────────────────────────────────────────
                FieldLabel(label: 'Select Time', isRequired: true),
                const SizedBox(height: AppDimens.smMd),
                _StyledDropdown(
                  options: timeModeOptions,
                  values: timeModeValues,
                  value: _selectedTimeMode,
                  onChanged: (v) {
                    _selectedTimeMode = v;

                    if (isFlexibleTime) {
                      _startTimeCtrl.clear();
                      _endTimeCtrl.clear();
                    }

                    setState(() {});
                  },
                ),

                const SizedBox(height: AppDimens.smMd),

                // ── Start and End time ────────────────────────────────────────
                if (!isFlexibleTime) ...[
                  Row(
                    mainAxisSize: MainAxisSize.max,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: CustomTextField(
                          controller: _startTimeCtrl,
                          keyboardType: TextInputType.datetime,
                          hint: 'Start time',
                          readOnly: true,
                          suffixIcon: Icon(Icons.watch_later_outlined),
                          onTap: () async {
                            final picked = await _showTimePicker(context);

                            if (picked != null) {
                              _startTimeCtrl.text = picked.format12Hour();

                              setState(() {});
                            }
                          },
                          validator: (v) =>
                              Validators.field(v, name: 'Start time'),
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                          'To',
                          style: GoogleFonts.inter(
                            fontWeight: FontWeight.w400,
                            fontSize: 14,
                            color: AppColors.textPrimary,
                            fontStyle: FontStyle.normal,
                          ),
                        ),
                      ),

                      Expanded(
                        child: CustomTextField(
                          controller: _endTimeCtrl,
                          keyboardType: TextInputType.datetime,
                          readOnly: true,
                          hint: 'End time',
                          suffixIcon: Icon(Icons.watch_later_outlined),
                          onTap: () async {
                            final picked = await _showTimePicker(context);

                            if (picked != null) {
                              _endTimeCtrl.text = picked.format12Hour();

                              setState(() {});
                            }
                          },
                          validator: (v) =>
                              Validators.field(v, name: 'End time'),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppDimens.md),
                ],

                // ── Frequency ────────────────────────────────────────
                if (isMultipleTask) ...[
                  FieldLabel(label: 'Frequency', isRequired: true),
                  const SizedBox(height: AppDimens.smMd),

                  _StyledDropdown(
                    options: frequencyOptions,
                    values: frequencyValues,
                    value: _selectedFrequency,
                    onChanged: (v) {
                      _selectedFrequency = v;

                      if (isDailyFrequency) _selectedDays.clear();

                      setState(() {});
                    },
                  ),

                  const SizedBox(height: AppDimens.smMd),
                ],

                if (!isDailyFrequency) ...[
                  FieldLabel(label: 'Days', isRequired: true),
                  const SizedBox(height: AppDimens.smMd),
                  Wrap(
                    spacing: 5,
                    children: List.generate(dayLabels.length, (index) {
                      final day = dayValues[index];
                      final isExist = _selectedDays.contains(day);

                      return DayChip(
                        label: dayLabels[index],
                        isSelected: isExist,
                        onTap: () {
                          if (isExist) {
                            _selectedDays.removeWhere((el) => el == day);
                          } else {
                            _selectedDays.add(day);
                          }

                          setState(() {});
                        },
                      );
                    }),
                  ),

                  const SizedBox(height: AppDimens.smMd),
                ],

                // ── Budget ────────────────────────────────────────
                if (!isMultipleTask) ...[
                  FieldLabel(label: 'Budget', isRequired: true),
                  const SizedBox(height: AppDimens.smMd),
                  CustomTextField(
                    controller: _budgetCtrl,
                    hint: 'Enter budget',
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'^\d*\.?\d{0,2}'),
                      ),
                    ],
                    validator: (v) => Validators.budget(v, name: 'Budget'),
                  ),

                  const SizedBox(height: AppDimens.md),
                ],

                // ── Location ────────────────────────────────────────
                FieldLabel(label: 'Location', isRequired: true),
                const SizedBox(height: AppDimens.smMd),
                CustomTextField(
                  controller: _locationCtrl,
                  hint: 'Enter your location',
                  keyboardType: TextInputType.streetAddress,
                  validator: (v) =>
                      Validators.field(v, name: 'Location', minLength: 2),
                ),
                const SizedBox(height: AppDimens.md),

                // ── Total Hours frequency and value ────────────────────────────────────────
                if (isMultipleTask) ...[
                  FieldLabel(label: 'Total Hours', isRequired: true),
                  const SizedBox(height: AppDimens.smMd),
                  Row(
                    mainAxisSize: MainAxisSize.max,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: _StyledDropdown(
                          options: periodOptions,
                          values: periodValues,
                          value: _selectedTotalHoursPeriod,
                          onChanged: (v) {
                            _selectedTotalHoursPeriod = v;

                            setState(() {});
                          },
                        ),
                      ),

                      SizedBox(width: 10),

                      Expanded(
                        child: CustomTextField(
                          controller: _totalHoursCtrl,
                          hint: 'Enter total hours',
                          keyboardType: TextInputType.number,
                          validator: (v) =>
                              Validators.notNull(v, name: 'Total hours'),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'^\d*\.?\d{0,2}'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimens.md),
                ],

                // ── Budget frequency and the value ────────────────────────────────────────
                if (isMultipleTask) ...[
                  FieldLabel(label: 'Budget', isRequired: true),
                  const SizedBox(height: AppDimens.smMd),
                  Row(
                    mainAxisSize: MainAxisSize.max,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: _StyledDropdown(
                          options: periodOptions,
                          values: periodValues,
                          value: _selectedWeeklyBudgetPeriod,
                          onChanged: (v) {
                            _selectedWeeklyBudgetPeriod = v;

                            setState(() {});
                          },
                        ),
                      ),

                      SizedBox(width: 10),

                      Expanded(
                        child: CustomTextField(
                          controller: _budgetCtrl,
                          hint: 'Enter your budget',
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'^\d*\.?\d{0,2}'),
                            ),
                          ],
                          validator: (v) =>
                              Validators.budget(v, name: 'Budget'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimens.md),
                ],

                FieldLabel(label: 'Photos'),
                const SizedBox(height: AppDimens.smMd),
                _PhotoUploadSection(
                  photos: _selectedPhotos,
                  onAdd: (JobPhotoRequest value) {
                    setState(() => _selectedPhotos.add(value));
                  },
                  onRemove: (int index) {
                    setState(() => _selectedPhotos.removeAt(index));
                  },
                  onUploadingChanged: (value) {},
                ),

                if (serviceState.errorMessage != null)
                  const SizedBox(height: AppDimens.md),

                if (serviceState.errorMessage != null)
                  Text(
                    serviceState.errorMessage ?? '',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w400,
                      fontSize: 12,
                      color: AppColors.error,
                      fontStyle: FontStyle.normal,
                    ),
                  ),
                const SizedBox(height: AppDimens.md),

                // ── Post Request ────────────────────────────────────────
                if (serviceState.status != PostTaskStatus.loading)
                  PrimaryButton(
                    label: 'Post Request',
                    isLoading: false,
                    onPressed: _onPostRequest,
                  ),

                if (serviceState.status == PostTaskStatus.loading)
                  Center(child: CircularProgressIndicator()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _onAiIconTap() {
    final text = _descriptionCtrl.text.trim();

    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Enter a description first to get AI category suggestions.',
          ),
        ),
      );

      return;
    }

    ref.read(aiAnalysisProvider.notifier).analyze(text);
  }

  Future<DateTime?> _showDatePicker(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    return picked;
  }

  Future<TimeOfDay?> _showTimePicker(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    return picked;
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AppColors.error),
    );
  }

  Future<void> _onPostRequest() async {
    final isValid = _formKey.currentState?.validate();
    if (isValid == false) return;

    final aiAnalysisState = ref.read(aiAnalysisProvider);
    final categoryId = aiAnalysisState.selected?.id ?? _selectedCategory?.value;

    if (categoryId == null) {
      _showError('Please select a category.');

      return;
    }

    final photos = <JobPhotoRequest>[];
    if (_selectedPhotos.isNotEmpty) {
      photos.addAll(await _uploadPhotos(_selectedPhotos));
    }

    final startTime = !isFlexibleTime ? _startTimeCtrl.text.trim() : null;
    final endTime = !isFlexibleTime ? _endTimeCtrl.text.trim() : null;

    final request = CreateJobRequest(
      title: _serviceTitleCtrl.text.trim(),
      description: _descriptionCtrl.text.trim(),
      categoryId: categoryId,

      serviceDuration: _selectedDuration,
      startDate: _startDateCtrl.text.trim(),
      endDate: isMultipleTask ? _endDateCtrl.text.trim() : null,

      isFlexibleTime: isFlexibleTime,
      startTime: startTime?.to24HourFormat(),
      endTime: endTime?.to24HourFormat(),

      frequency: isMultipleTask ? _selectedFrequency : null,
      scheduledDays: !isDailyFrequency ? _selectedDays : <String>[],

      locationText: _locationCtrl.text.trim(),

      totalHoursPeriod: isMultipleTask ? _selectedTotalHoursPeriod : null,
      totalHours: isMultipleTask
          ? double.tryParse(_totalHoursCtrl.text.trim()) ?? 0
          : null,

      budgetPeriod: isMultipleTask ? _selectedWeeklyBudgetPeriod : null,
      budgetPrice: double.tryParse(_budgetCtrl.text) ?? 0.0,

      photos: photos,
    );

    log(request.toJson().toString());

    final success = await ref
        .read(postTaskProvider.notifier)
        .createJob(request);

    if (success && mounted) {
      await TaskDraftService.clearLocalDraft();
      if (!mounted) return;
      context.pop();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Your job has been posted successfully!'),
          backgroundColor: AppColors.success,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  /// Uploads any pending photos then calls the post task API.
  Future<List<JobPhotoRequest>> _uploadPhotos(
    List<JobPhotoRequest> photos,
  ) async {
    List<JobPhotoRequest> finalPhotos = <JobPhotoRequest>[];

    try {
      final rawFiles = photos
          .map(
            (p) => (
              bytes: Uint8List.fromList(p.previewBytes!),
              fileName: p.fileName ?? 'photo.jpg',
            ),
          )
          .toList();

      final uploaded = await FileUploadHelper().uploadRawFiles(
        files: rawFiles,
        folder: StorageFolder.jobs,
      );

      // Replace pending entries with real blob URLs (preserving order)
      int uploadIdx = 0;
      finalPhotos = photos.map((p) {
        if (p.fileUrl.isEmpty &&
            p.previewBytes != null &&
            uploadIdx < uploaded.length) {
          final res = uploaded[uploadIdx++];

          return JobPhotoRequest(
            fileUrl: res.blobUrl,
            sortOrder: p.sortOrder,
            fileName: p.fileName,
            previewBytes: p.previewBytes,
          );
        }

        return p;
      }).toList();

      return finalPhotos;
    } catch (e) {
      if (mounted) _showError('Photo upload failed: $e');

      return [];
    }
  }
}

class DayChip extends StatelessWidget {
  const DayChip({
    super.key,
    required this.label,
    this.isSelected = false,
    this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primary : null,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(width: 1, color: AppColors.primary),
      ),
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      margin: EdgeInsets.only(bottom: 5),
      child: InkWell(
        onTap: onTap,
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontWeight: FontWeight.w400,
            fontSize: 12,
            color: isSelected ? AppColors.textWhite : AppColors.primary,
            fontStyle: FontStyle.normal,
          ),
        ),
      ),
    );
  }
}

class FieldLabel extends StatelessWidget {
  final String label;
  final bool isRequired;

  const FieldLabel({super.key, required this.label, this.isRequired = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: AppDimens.fontMd,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        if (isRequired) ...[
          const SizedBox(width: AppDimens.xs),
          const Text(
            '*',
            style: TextStyle(
              color: Color(0xFFE62F2F),
              fontWeight: FontWeight.w700,
              fontSize: AppDimens.fontMd,
            ),
          ),
        ],
      ],
    );
  }
}

class _StyledDropdown extends StatelessWidget {
  final String value;
  final List<String> options;
  final List<String> values;
  final ValueChanged<String> onChanged;

  const _StyledDropdown({
    required this.value,
    required this.options,
    required this.values,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppDimens.inputHeight,
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.smMd),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          value: value,
          dropdownColor: AppColors.surface,
          style: const TextStyle(
            fontSize: AppDimens.fontMd,
            color: AppColors.textPrimary,
          ),
          items: List.generate(options.length, (i) {
            return DropdownMenuItem<String>(
              value: values[i],
              child: Text(options[i]),
            );
          }),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }
}

class _PhotoUploadSection extends StatefulWidget {
  final List<JobPhotoRequest> photos;
  final ValueChanged<JobPhotoRequest> onAdd;
  final ValueChanged<int> onRemove;
  final ValueChanged<bool>? onUploadingChanged;

  const _PhotoUploadSection({
    required this.photos,
    required this.onAdd,
    required this.onRemove,
    this.onUploadingChanged,
  });

  @override
  State<_PhotoUploadSection> createState() => _PhotoUploadSectionState();
}

class _PhotoUploadSectionState extends State<_PhotoUploadSection> {
  bool _isUploading = false;

  Future<void> _pickAndUpload() async {
    setState(() => _isUploading = true);
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.image,
        withData: true,
        withReadStream: true,
        allowMultiple: true,
      );
      if (result == null || result.files.isEmpty) return;

      for (final file in result.files) {
        Uint8List? bytes = file.bytes;
        if (bytes == null && file.readStream != null) {
          final chunks = <int>[];
          await for (final chunk in file.readStream!) {
            chunks.addAll(chunk);
          }
          bytes = Uint8List.fromList(chunks);
        } else if (bytes == null && file.path != null) {
          bytes = await File(file.path!).readAsBytes();
        }
        if (bytes == null) continue;

        widget.onAdd(
          JobPhotoRequest(
            fileUrl: '',
            sortOrder: widget.photos.length,
            fileName: file.name,
            previewBytes: bytes.toList(),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not load photo: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Drop zone ─────────────────────────────────────────────────────
        GestureDetector(
          onTap: _isUploading ? null : _pickAndUpload,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: AppDimens.xl),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(AppDimens.radiusMd),
              border: Border.all(
                color: AppColors.cardBorder,
                style: BorderStyle.solid,
              ),
            ),
            child: _isUploading
                ? const Center(
                    child: SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.cloud_upload_outlined,
                        size: AppDimens.iconXxl,
                        color: AppColors.textHint,
                      ),
                      const SizedBox(height: AppDimens.sm),
                      RichText(
                        text: const TextSpan(
                          style: TextStyle(
                            fontSize: AppDimens.fontMd,
                            color: AppColors.textSecondary,
                          ),
                          children: [
                            TextSpan(text: 'Drag your file or '),
                            TextSpan(
                              text: 'browse',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppDimens.xs),
                      const Text(
                        'Max 10 MB file are allowed',
                        style: TextStyle(
                          fontSize: AppDimens.fontSm,
                          color: AppColors.textHint,
                        ),
                      ),
                    ],
                  ),
          ),
        ),

        // ── Photo thumbnails ──────────────────────────────────────────────
        if (widget.photos.isNotEmpty) ...[
          const SizedBox(height: AppDimens.md),
          Wrap(
            spacing: AppDimens.sm,
            runSpacing: AppDimens.sm,
            children: List.generate(widget.photos.length, (i) {
              return _PhotoTile(
                photo: widget.photos[i],
                onRemove: () => widget.onRemove(i),
              );
            }),
          ),
        ],
      ],
    );
  }
}

class _PhotoTile extends StatelessWidget {
  final JobPhotoRequest photo;
  final VoidCallback onRemove;

  const _PhotoTile({required this.photo, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    const double size = 90.0;
    final name =
        photo.fileName ??
        Uri.tryParse(photo.fileUrl)?.pathSegments.lastOrNull ??
        'Photo';

    return SizedBox(
      width: size,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                child: photo.previewBytes != null
                    ? Image.memory(
                        Uint8List.fromList(photo.previewBytes!),
                        width: size,
                        height: size,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stack) =>
                            _thumbPlaceholder(size),
                      )
                    : Image.network(
                        photo.fileUrl,
                        width: size,
                        height: size,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stack) =>
                            _thumbPlaceholder(size),
                      ),
              ),
              Positioned(
                top: -6,
                right: -6,
                child: GestureDetector(
                  onTap: onRemove,
                  child: Container(
                    padding: const EdgeInsets.all(AppDimens.xxs),
                    decoration: const BoxDecoration(
                      color: AppColors.error,
                      shape: BoxShape.circle,
                    ),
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
          const SizedBox(height: AppDimens.xs),
          Text(
            name,
            style: const TextStyle(
              fontSize: AppDimens.fontSm,
              color: AppColors.textSecondary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _thumbPlaceholder(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
      ),
      child: const Icon(
        Icons.insert_drive_file,
        color: AppColors.textHint,
        size: 32,
      ),
    );
  }
}
