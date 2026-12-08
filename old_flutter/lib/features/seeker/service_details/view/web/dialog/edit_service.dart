import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/core/utils/file_upload_helper.dart';
import 'package:service_marketplace_au_frontend/core/utils/validators.dart';
import 'package:service_marketplace_au_frontend/features/landing/viewmodel/category_provider.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/model/put_update_service_detail/put_update_service_detail_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/viewmodel/service_viewmodel.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/features/storage/model/storage_folder.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_calendar_box.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_clock_box.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_combo_box.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_input_box.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_paginated_combo_box.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/dialog/dialog_header.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/dialog/labelled_widget.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/photo_gallery.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

Future<bool?> showEditServiceDialog(
  BuildContext context, {
  required String jobId,
  required bool disableBudgetEdit,
}) {
  return showDialog<bool>(
    context: context,
    builder: (_) =>
        EditServiceDialog(jobId: jobId, disableBudgetEdit: disableBudgetEdit),
  );
}

class EditServiceDialog extends StatelessWidget {
  final String jobId;
  final bool disableBudgetEdit;
  final GlobalKey<_EditFormState> _formKey;

  EditServiceDialog({
    super.key,
    required this.jobId,
    required this.disableBudgetEdit,
  }) : _formKey = GlobalKey<_EditFormState>();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.background,
      insetPadding: const EdgeInsets.symmetric(horizontal: AppDimens.mdLg),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: 400,
          maxWidth: 512,
          minHeight: 500,
          maxHeight: 720,
        ),
        child: Container(
          padding: const EdgeInsets.all(AppDimens.md),
          child: Column(
            spacing: AppDimens.md,
            children: [
              DialogHeader(title: "Edit Service"),
              Expanded(
                child: _EditForm(
                  key: _formKey,
                  jobId: jobId,
                  disableBudgetEdit: disableBudgetEdit,
                ),
              ),
              _Actions(jobId: jobId, formKey: _formKey),
            ],
          ),
        ),
      ),
    );
  }
}

class _EditForm extends ConsumerStatefulWidget {
  final String jobId;
  final bool disableBudgetEdit;
  const _EditForm({
    super.key,
    required this.jobId,
    required this.disableBudgetEdit,
  });

  @override
  ConsumerState<_EditForm> createState() => _EditFormState();
}

class _EditFormState extends ConsumerState<_EditForm> {
  late final TextEditingController serviceTitleController;
  late final TextEditingController serviceDescriptionController;
  late final TextEditingController budgetController;
  late final TextEditingController locationController;
  late final TextEditingController totalHoursController;

  List<String> remoteUrls = [];
  List<PlatformFile> localFiles = [];

  String? selectedCategoryId;
  int selectedCategoryIndex = -1;
  String selectedDuration = "single_task";
  String selectedFrequency = "daily";
  List<String> selectedScheduledDays = [];
  String selectedTotalHoursPeriod = "weekly";
  DateTime startDate = DateTime.now();
  DateTime? endDate;
  String startTime = "09:00";
  String endTime = "17:00";
  bool isFlexibleTime = true;
  bool _isInitialized = false;

  // Validation errors
  String? _titleError;
  String? _descriptionError;
  String? _categoryError;
  String? _totalHoursError;
  String? _locationError;
  String? _scheduledDayError;
  String? _budgetError;

  bool validate() {
    setState(() {
      _titleError = serviceTitleController.text.trim().isEmpty
          ? "Service title is required"
          : null;
      _descriptionError = serviceDescriptionController.text.trim().isEmpty
          ? "Description is required"
          : null;
      _categoryError = selectedCategoryId == null
          ? "Category is required"
          : null;

      if (!widget.disableBudgetEdit) {
        _budgetError = Validators.budget(budgetController.text);
      } else {
        _budgetError = null;
      }

      if (selectedDuration != "single_task") {
        final value = totalHoursController.text.trim();
        final hours = double.tryParse(value);
        if (value.isEmpty) {
          _totalHoursError = "Total hours is required";
        } else if (hours == null) {
          _totalHoursError = "Enter a valid number of hours";
        } else {
          _totalHoursError = null;
        }
      } else {
        _totalHoursError = null;
      }

      _locationError = locationController.text.trim().isEmpty
          ? "Location is required"
          : null;

      _scheduledDayError =
          (selectedFrequency == "custom" && selectedScheduledDays.isEmpty)
          ? "Please select a scheduled day"
          : null;
    });

    return _titleError == null &&
        _descriptionError == null &&
        _categoryError == null &&
        _budgetError == null &&
        _totalHoursError == null &&
        _locationError == null &&
        _scheduledDayError == null;
  }

  @override
  void initState() {
    super.initState();
    serviceTitleController = TextEditingController();
    serviceDescriptionController = TextEditingController();
    budgetController = TextEditingController();
    locationController = TextEditingController();
    totalHoursController = TextEditingController();
  }

  @override
  void dispose() {
    serviceTitleController.dispose();
    serviceDescriptionController.dispose();
    budgetController.dispose();
    locationController.dispose();
    totalHoursController.dispose();
    super.dispose();
  }

  // Combined list for the gallery to display both remote and local previews
  List<String> get _allPreviewUrls => [
    ...remoteUrls,
    ...localFiles.map(
      (f) => Uri.dataFromBytes(f.bytes!, mimeType: 'image/*').toString(),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final serviceDetail = ref.watch(serviceDetailProvider(widget.jobId));

    return serviceDetail.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text("Error loading service: $err")),
      data: (data) {
        if (data != null && !_isInitialized) {
          // Initialize controllers with existing data
          remoteUrls = data.data.photos.map((p) => p.fileUrl).toList();
          serviceTitleController.text = data.data.title;
          serviceDescriptionController.text = data.data.description;
          budgetController.text = data.data.budgetPrice.toString();
          locationController.text = data.data.locationText;

          final d = data.data;
          totalHoursController.text = d.totalHours?.toString() ?? '0';
          selectedDuration = d.serviceDuration ?? "single_task";
          selectedFrequency = d.frequency ?? "daily";
          selectedScheduledDays = List<String>.from(d.scheduledDays ?? []);
          if (selectedFrequency == "custom" &&
              selectedScheduledDays.isEmpty) {
            selectedScheduledDays.add("monday");
          }
          selectedTotalHoursPeriod = d.totalHoursPeriod ?? "weekly";
          startDate =
              DateTime.tryParse(d.startDate ?? '') ?? DateTime.now();
          endDate = d.endDate != null
              ? DateTime.tryParse(d.endDate!)
              : null;
          final rawStart = d.startTime ?? "09:00";
          startTime = rawStart.contains(':')
              ? rawStart
                    .split(':')
                    .take(2)
                    .map((p) => p.trim().padLeft(2, '0'))
                    .join(':')
              : "09:00";

          final rawEnd = d.endTime ?? "17:00";
          endTime = rawEnd.contains(':')
              ? rawEnd
                    .split(':')
                    .take(2)
                    .map((p) => p.trim().padLeft(2, '0'))
                    .join(':')
              : "17:00";

          isFlexibleTime = d.isFlexibleTime ?? true;

          selectedCategoryId = d.category['id'] as String?;

          _isInitialized = true;
        }
        return _buildForm();
      },
    );
  }

  Widget _buildForm() {
    final List<String> durationOptions = [
      "single_task",
      "1_month",
      "3_months",
      "6_months",
    ];
    final List<String> frequencyOptions = ["daily", "custom"];
    final List<String> periodOptions = ["weekly", "fortnightly", "monthly"];
    final List<String> daysOfWeek = [
      "monday",
      "tuesday",
      "wednesday",
      "thursday",
      "friday",
      "saturday",
      "sunday",
    ];

    final int durationIndex = durationOptions.indexOf(selectedDuration);
    final int frequencyIndex = frequencyOptions.indexOf(selectedFrequency);
    final int periodIndex = periodOptions.indexOf(selectedTotalHoursPeriod);

    return SingleChildScrollView(
      child: Column(
        spacing: AppDimens.md,
        children: [
          CustomInputBox(
            controller: serviceTitleController,
            labelText: "Service Title",
            hintText: "e.g. Deep Clean 3-Bedroom House",
            isRequired: true,
            errorText: _titleError,
            onChanged: (val) => setState(() => _titleError = null),
            border: BorderSide(color: AppColors.cardBorder, width: 1),
            maxCharacters: 160,
          ),
          CustomInputBox(
            controller: serviceDescriptionController,
            labelText: "Description",
            hintText:
                "e.g. Looking for a reliable cleaner to deep clean our three-bedroom apartment once a week for the next ",
            maxLines: 5,
            isRequired: true,
            errorText: _descriptionError,
            onChanged: (val) => setState(() => _descriptionError = null),
            border: BorderSide(color: AppColors.cardBorder, width: 1),
            maxCharacters: 2000,
          ),
          Row(
            spacing: AppDimens.md,
            children: [
              Expanded(
                child: CustomPaginatedComboBox(
                  labelText: "Category",
                  hintText: "Select Category",
                  selectedIndex: selectedCategoryIndex,
                  selectedValue: selectedCategoryId,
                  isRequired: true,
                  errorText: _categoryError,
                  border: BorderSide(color: AppColors.cardBorder, width: 1),
                  dropdownBorder: Border.all(
                    color: AppColors.cardBorder,
                    width: 1,
                  ),
                  fetchPage: (page) async {
                    final response = await ref.read(
                      categoryPageProvider(page).future,
                    );
                    return response.items.map((cat) {
                      return DropdownMenuItem<String>(
                        value: cat.value,
                        child: Text(cat.level),
                      );
                    }).toList();
                  },
                  onChanged: (index, selectedItem) {
                    setState(() {
                      selectedCategoryId = selectedItem.value;
                      selectedCategoryIndex = index;
                      _categoryError = null;
                    });
                  },
                ),
              ),
              Expanded(
                child: CustomInputBox(
                  controller: budgetController,
                  labelText: "Budget",
                  hintText: "e.g \$125",
                  isRequired: true,
                  errorText: _budgetError,
                  enabled: !widget.disableBudgetEdit,
                  border: BorderSide(color: AppColors.cardBorder, width: 1),
                ),
              ),
            ],
          ),
          CustomComboBox(
            labelText: "Service Duration",
            hintText: "Single Task",
            selectedIndex: durationIndex != -1 ? durationIndex : 0,
            isRequired: true,
            items: durationOptions
                .map(
                  (d) => DropdownMenuItem(
                    value: d,
                    child: Text(d.replaceAll('_', ' ')),
                  ),
                )
                .toList(),
            onChanged: (index) {
              setState(() {
                selectedDuration = durationOptions[index];
                if (selectedDuration == "single_task") {
                  endDate = null;
                } else if (selectedDuration == "1_month") {
                  endDate = startDate.add(const Duration(days: 30));
                } else if (selectedDuration == "3_months") {
                  endDate = startDate.add(const Duration(days: 90));
                } else if (selectedDuration == "6_months") {
                  endDate = startDate.add(const Duration(days: 180));
                }
              });
            },
          ),
          if (selectedDuration != "single_task") ...[
            Row(
              spacing: AppDimens.md,
              children: [
                Expanded(
                  child: CustomInputBox(
                    controller: totalHoursController,
                    labelText: "Total Hours",
                    hintText: "e.g. 8",
                    isRequired: true,
                    errorText: _totalHoursError,
                    onChanged: (val) => setState(() => _totalHoursError = null),
                    border: BorderSide(color: AppColors.cardBorder, width: 1),
                  ),
                ),
                Expanded(
                  child: CustomComboBox(
                    labelText: "Period",
                    hintText: "Weekly",
                    selectedIndex: periodIndex != -1 ? periodIndex : 0,
                    isRequired: true,
                    items: const [
                      DropdownMenuItem(value: "weekly", child: Text("Weekly")),
                      DropdownMenuItem(
                        value: "fortnightly",
                        child: Text("Fortnightly"),
                      ),
                      DropdownMenuItem(
                        value: "monthly",
                        child: Text("Monthly"),
                      ),
                    ],
                    onChanged: (index) {
                      setState(() {
                        selectedTotalHoursPeriod = periodOptions[index];
                      });
                    },
                  ),
                ),
              ],
            ),
            CustomComboBox(
              labelText: "Frequency",
              hintText: "Select Frequency",
              selectedIndex: frequencyIndex != -1 ? frequencyIndex : 0,
              isRequired: true,
              items: const [
                DropdownMenuItem(value: "daily", child: Text("Daily")),
                DropdownMenuItem(value: "custom", child: Text("Custom")),
              ],
              onChanged: (index) {
                setState(() {
                  selectedFrequency = frequencyOptions[index];
                });
              },
            ),
            if (selectedFrequency == "custom")
              LabelledWidget(
                label: "Scheduled Days",
                isRequired: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: AppDimens.sm,
                      runSpacing: AppDimens.sm,
                      children: daysOfWeek.map((day) {
                        final isSelected = selectedScheduledDays.contains(day);
                        return FilterChip(
                          label: Text(day[0].toUpperCase() + day.substring(1)),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              if (selected) {
                                selectedScheduledDays.add(day);
                              } else {
                                selectedScheduledDays.remove(day);
                              }
                              _scheduledDayError = null;
                            });
                          },
                          selectedColor: AppColors.primary.withValues(
                            alpha: 0.1,
                          ),
                          checkmarkColor: AppColors.primary,
                          labelStyle: TextStyle(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.textSecondary,
                            fontSize: AppDimens.fontSmMd,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppDimens.radiusMd,
                            ),
                            side: BorderSide(
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.cardBorder,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    if (_scheduledDayError != null)
                      Padding(
                        padding: const EdgeInsets.only(top: AppDimens.xs),
                        child: Text(
                          _scheduledDayError!,
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 12,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
          ],
          Row(
            spacing: AppDimens.md,
            children: [
              Expanded(
                child: CustomCalendarBox(
                  label: "Start Date",
                  value: startDate,
                  isRequired: true,
                  firstDate: startDate,
                  onChanged: (date) {
                    setState(() {
                      startDate = date;
                      if (selectedDuration == "single_task") {
                        endDate = date;
                      }
                    });
                  },
                ),
              ),
              if (selectedDuration != "single_task")
                Expanded(
                  child: CustomCalendarBox(
                    label: "End Date",
                    value: endDate,
                    isRequired: true,
                    onChanged: (date) {
                      setState(() {
                        endDate = date;
                      });
                    },
                  ),
                ),
            ],
          ),
          LabelledWidget(
            label: "Select Time",
            isRequired: true,
            border: BorderSide.none,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppDimens.md,
              children: [
                CustomComboBox(
                  hintText: "Select Time Preference",
                  selectedIndex: isFlexibleTime ? 0 : 1,
                  items: const [
                    DropdownMenuItem(
                      value: "true",
                      child: Text("I am flexible"),
                    ),
                    DropdownMenuItem(
                      value: "false",
                      child: Text("Custom Time"),
                    ),
                  ],
                  onChanged: (index) {
                    setState(() {
                      isFlexibleTime = (index) == 0;
                    });
                  },
                ),
                if (!isFlexibleTime)
                  Row(
                    spacing: AppDimens.sm,
                    children: [
                      Expanded(
                        child: CustomClockBox(
                          hintText: startTime,
                          onChanged: (value) {
                            setState(() {
                              startTime =
                                  '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';
                            });
                          },
                        ),
                      ),
                      const Text("To"),
                      Expanded(
                        child: CustomClockBox(
                          hintText: endTime,
                          onChanged: (value) {
                            setState(() {
                              endTime =
                                  '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';
                            });
                          },
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          CustomInputBox(
            controller: locationController,
            labelText: "Location",
            hintText: "e.g. Surry Hills, NSW",
            isRequired: true,
            errorText: _locationError,
            onChanged: (val) => setState(() => _locationError = null),
            border: BorderSide(color: AppColors.cardBorder, width: 1),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: LabelledWidget(
              label: "Photos",
              child: PhotoGallery(
                imageUrls: _allPreviewUrls,
                isEditMode: true,
                onAdd: () async {
                  final result = await FilePicker.pickFiles(
                    type: FileType.image,
                    allowMultiple: true,
                    withData: true,
                  );
                  if (result != null) {
                    setState(() {
                      localFiles.addAll(result.files);
                    });
                  }
                },
                onRemove: (index) {
                  setState(() {
                    if (index < remoteUrls.length) {
                      remoteUrls.removeAt(index);
                    } else {
                      localFiles.removeAt(index - remoteUrls.length);
                    }
                  });
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Actions extends ConsumerWidget {
  final String jobId;
  final GlobalKey<_EditFormState> formKey;
  const _Actions({required this.jobId, required this.formKey});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailState = ref.watch(serviceDetailViewModelProvider);
    return Row(
      spacing: AppDimens.mdLg,
      children: [
        Expanded(
          child: PrimaryButton(
            label: "Back to Edit",
            height: 44,
            onPressed: () => context.pop(),
            isOutlined: true,
            textColor: AppColors.textSecondary,
            borderSide: BorderSide(color: AppColors.cardBorder, width: 1),
          ),
        ),
        Expanded(
          child: PrimaryButton(
            label: "Save Changes",
            height: 44,
            isLoading: detailState.isLoading,
            onPressed: () async {
              final formState = formKey.currentState;
              if (formState == null) return;

              if (!formState.validate()) return;
              try {
                List<String> newlyUploadedUrls = [];
                if (formState.localFiles.isNotEmpty) {
                  final uploadHelper = FileUploadHelper();
                  final uploadResults = await uploadHelper.uploadRawFiles(
                    files: formState.localFiles
                        .map((f) => (bytes: f.bytes!, fileName: f.name))
                        .toList(),
                    folder: StorageFolder.jobs,
                  );
                  newlyUploadedUrls = uploadResults
                      .map((u) => u.blobUrl)
                      .toList();
                }

                List<PutUpdateAJobPhoto> finalPhotos =
                    [...formState.remoteUrls, ...newlyUploadedUrls]
                        .asMap()
                        .entries
                        .map(
                          (entry) => PutUpdateAJobPhoto(
                            fileUrl: entry.value,
                            sortOrder: entry.key,
                          ),
                        )
                        .toList();

                final bool isSingleTask =
                    formState.selectedDuration == 'single_task';
                final double? parsedBudget = double.tryParse(
                  formState.budgetController.text.trim(),
                );
                final request = PutUpdateServiceDetailRequest(
                  id: jobId,
                  title: formState.serviceTitleController.text,
                  description: formState.serviceDescriptionController.text,
                  categoryId: formState.selectedCategoryId ?? "",
                  locationText: formState.locationController.text,
                  serviceDuration: formState.selectedDuration,
                  startDate: formState.startDate
                      .toIso8601String()
                      .split('T')
                      .first,
                  endDate: isSingleTask
                      ? null
                      : formState.endDate!.toIso8601String().split('T').first,
                  isFlexibleTime: formState.isFlexibleTime,
                  budgetPrice: parsedBudget,
                  startTime: formState.isFlexibleTime
                      ? null
                      : formState.startTime,
                  endTime: formState.isFlexibleTime ? null : formState.endTime,
                  frequency: isSingleTask ? null : formState.selectedFrequency,
                  scheduledDays: isSingleTask
                      ? null
                      : (formState.selectedFrequency == 'daily'
                            ? []
                            : formState.selectedScheduledDays),
                  totalHours: isSingleTask
                      ? null
                      : formState.totalHoursController.text,
                  totalHoursPeriod: isSingleTask
                      ? null
                      : formState.selectedTotalHoursPeriod,
                  photos: finalPhotos,
                );

                await ref
                    .read(serviceDetailViewModelProvider.notifier)
                    .onEditJobDone(serviceId: jobId, request: request);

                if (context.mounted &&
                    !ref.read(serviceDetailViewModelProvider).hasError) {
                  ref.invalidate(serviceDetailProvider(jobId));
                  Navigator.of(context).pop(true);
                }

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("Job edited successfully"),
                    backgroundColor: Colors.green,
                  ),
                );
              } on DioException catch (e) {
                String message =
                    e.response?.data['message'] ?? "Something went wrong";
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(message),
                    backgroundColor: Colors.redAccent,
                  ),
                );
                context.pop();
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(e.toString()),
                    backgroundColor: Colors.redAccent,
                  ),
                );
                context.pop();
              }
            },
          ),
        ),
      ],
    );
  }
}
