import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/file_upload_helper.dart';
import 'package:service_marketplace_au_frontend/core/utils/validators.dart';
import 'package:service_marketplace_au_frontend/features/landing/viewmodel/category_provider.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/model/put_update_service_detail/put_update_service_detail_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/viewmodel/service_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/storage/model/storage_folder.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_paginated_combo_box.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/app_bars/secondary_app_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/multi_image_picker.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/multi_select_chip.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/text_forms/calendar_text_form_field.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/text_forms/dropdown_text_form_field.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/text_forms/primary_text_form_field.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/mobile/text_forms/time_picker_form_field.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

class EditServiceDetailsPage extends ConsumerStatefulWidget {
  final String serviceId;
  const EditServiceDetailsPage({super.key, required this.serviceId});

  @override
  ConsumerState<EditServiceDetailsPage> createState() =>
      _EditServiceDetailsPageState();
}

class _EditServiceDetailsPageState
    extends ConsumerState<EditServiceDetailsPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController serviceTitleController;
  late final TextEditingController serviceDescriptionController;
  late final TextEditingController budgetController;
  late final TextEditingController locationController;
  late final TextEditingController totalHoursController;
  late final TextEditingController startDateController;
  late final TextEditingController endDateController;

  late final ValueNotifier<String?> _selectedCategoryId;
  late final ValueNotifier<String> _selectedDuration;
  late final ValueNotifier<List<MultiImagePickerItem>> _pickedImages;

  late final ValueNotifier<String> _selectedFrequency;
  late final ValueNotifier<List<String>> _selectedScheduledDays;
  late final ValueNotifier<String> _selectedTotalHoursPeriod;
  late final ValueNotifier<DateTime> _startDate;
  late final ValueNotifier<DateTime?> _endDate;
  late final ValueNotifier<String?> _startTime;
  late final ValueNotifier<String?> _endTime;
  late final ValueNotifier<bool> _isFlexibleTime;

  List<String> _initialImageUrls = [];
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    serviceTitleController = TextEditingController();
    serviceDescriptionController = TextEditingController();
    budgetController = TextEditingController();
    locationController = TextEditingController();
    totalHoursController = TextEditingController();
    startDateController = TextEditingController();
    endDateController = TextEditingController();

    _selectedCategoryId = ValueNotifier(null);
    _selectedDuration = ValueNotifier("single_task");
    _pickedImages = ValueNotifier([]);

    _selectedFrequency = ValueNotifier("daily");
    _selectedScheduledDays = ValueNotifier([]);
    _selectedTotalHoursPeriod = ValueNotifier("weekly");
    _startDate = ValueNotifier(DateTime.now());
    _endDate = ValueNotifier(null);
    _startTime = ValueNotifier("09:00");
    _endTime = ValueNotifier("17:00");
    _isFlexibleTime = ValueNotifier(true);
  }

  @override
  void dispose() {
    serviceTitleController.dispose();
    serviceDescriptionController.dispose();
    budgetController.dispose();
    locationController.dispose();
    totalHoursController.dispose();
    startDateController.dispose();
    endDateController.dispose();

    _selectedCategoryId.dispose();
    _selectedDuration.dispose();
    _pickedImages.dispose();
    _selectedFrequency.dispose();
    _selectedScheduledDays.dispose();
    _selectedTotalHoursPeriod.dispose();
    _startDate.dispose();
    _endDate.dispose();
    _startTime.dispose();
    _endTime.dispose();
    _isFlexibleTime.dispose();
    super.dispose();
  }

  void _initializeData(dynamic data) {
    if (_isInitialized) return;
    final d = data.data;

    _initialImageUrls = d.photos
        .map<String>((p) => p.fileUrl as String)
        .toList();
    _pickedImages.value = _initialImageUrls
        .map((url) => MultiImagePickerItem(url: url))
        .toList();

    serviceTitleController.text = d.title;
    serviceDescriptionController.text = d.description;
    budgetController.text = "\$${d.budgetPrice}";
    locationController.text = d.locationText;
    totalHoursController.text = d.totalHours?.toString() ?? "0";

    _selectedDuration.value = d.serviceDuration ?? "single_task";
    _selectedCategoryId.value = d.category['id'] as String?;

    _selectedFrequency.value = d.frequency ?? "daily";
    _selectedScheduledDays.value = List<String>.from(d.scheduledDays ?? []);
    if (_selectedFrequency.value == "custom" &&
        _selectedScheduledDays.value.isEmpty) {
      _selectedScheduledDays.value = ["monday"];
    }

    _selectedTotalHoursPeriod.value = d.totalHoursPeriod ?? "weekly";
    _startDate.value = DateTime.tryParse(d.startDate ?? '') ?? DateTime.now();
    _endDate.value = d.endDate != null ? DateTime.tryParse(d.endDate!) : null;

    // Format dates for controllers DD/MM/YYYY
    if (_startDate.value != null) {
      final parts = _startDate.value
          .toIso8601String()
          .split('T')
          .first
          .split('-');
      if (parts.length == 3) {
        startDateController.text = "${parts[2]}/${parts[1]}/${parts[0]}";
      }
    }
    if (_endDate.value != null) {
      final parts = _endDate.value!
          .toIso8601String()
          .split('T')
          .first
          .split('-');
      if (parts.length == 3) {
        endDateController.text = "${parts[2]}/${parts[1]}/${parts[0]}";
      }
    }

    final rawStart = d.startTime ?? "09:00";
    _startTime.value = rawStart.contains(':')
        ? rawStart
              .split(':')
              .take(2)
              .map((p) => p.trim().padLeft(2, '0'))
              .join(':')
        : "09:00";

    final rawEnd = d.endTime ?? "17:00";
    _endTime.value = rawEnd.contains(':')
        ? rawEnd
              .split(':')
              .take(2)
              .map((p) => p.trim().padLeft(2, '0'))
              .join(':')
        : "17:00";

    _isFlexibleTime.value = d.isFlexibleTime ?? true;

    _isInitialized = true;
  }

  Future<void> _handleSave() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    try {
      // 1. Upload local files
      List<String> newlyUploadedUrls = [];
      final localFiles = _pickedImages.value
          .where((img) => img.isLocal)
          .toList();
      if (localFiles.isNotEmpty) {
        final uploadHelper = FileUploadHelper();
        final results = await uploadHelper.uploadRawFiles(
          files: localFiles
              .map(
                (img) =>
                    (bytes: img.bytes!, fileName: img.fileName ?? 'image.jpg'),
              )
              .toList(),
          folder: StorageFolder.jobs,
        );
        newlyUploadedUrls = results.map((u) => u.blobUrl).toList();
      }

      final remoteUrls = _pickedImages.value
          .where((img) => img.isRemote)
          .map((img) => img.url!)
          .toList();

      // 2. Construct final photo list
      final finalPhotos = [...remoteUrls, ...newlyUploadedUrls]
          .asMap()
          .entries
          .map((e) {
            return PutUpdateAJobPhoto(fileUrl: e.value, sortOrder: e.key);
          })
          .toList();

      final bool isSingleTask = _selectedDuration.value == 'single_task';

      final request = PutUpdateServiceDetailRequest(
        id: widget.serviceId,
        title: serviceTitleController.text.trim(),
        description: serviceDescriptionController.text.trim(),
        categoryId: _selectedCategoryId.value!,
        locationText: locationController.text.trim(),
        serviceDuration: _selectedDuration.value,
        startDate: _startDate.value.toIso8601String().split('T').first,
        endDate: isSingleTask
            ? null
            : _endDate.value!.toIso8601String().split('T').first,
        isFlexibleTime: _isFlexibleTime.value,
        startTime: _isFlexibleTime.value ? null : _startTime.value,
        endTime: _isFlexibleTime.value ? null : _endTime.value,
        frequency: isSingleTask ? null : _selectedFrequency.value,
        scheduledDays: isSingleTask
            ? null
            : (_selectedFrequency.value == 'daily'
                  ? []
                  : _selectedScheduledDays.value),
        totalHours: isSingleTask ? null : totalHoursController.text.trim(),
        totalHoursPeriod: isSingleTask ? null : _selectedTotalHoursPeriod.value,
        photos: finalPhotos,
      );

      await ref
          .read(serviceDetailViewModelProvider.notifier)
          .onEditJobDone(serviceId: widget.serviceId, request: request);

      if (!mounted) return;

      ref.invalidate(serviceDetailProvider(widget.serviceId));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Job edited successfully"),
          backgroundColor: Colors.green,
        ),
      );
      context.pop(true);
    } on DioException catch (e) {
      if (!mounted) return;
      String message = e.response?.data['message'] ?? "Something went wrong";
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final serviceDetailAsync = ref.watch(
      serviceDetailProvider(widget.serviceId),
    );
    final detailState = ref.watch(serviceDetailViewModelProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const SecondaryAppBar(title: "Edit Service"),
      body: serviceDetailAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text("Error: $err")),
        data: (data) {
          if (data != null) _initializeData(data);
          return _buildForm(
            disableBudgetEdit: data?.data.status != 'posted',
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.md),
          child: PrimaryButton(
            label: "Post Request",
            isLoading: detailState.isLoading,
            onPressed: _handleSave,
          ),
        ),
      ),
    );
  }

  DateTime _parseTimeString(String? timeStr) {
    if (timeStr == null || !timeStr.contains(':')) return DateTime.now();
    final parts = timeStr.split(':');
    final hour = int.tryParse(parts[0]) ?? 0;
    final minute = int.tryParse(parts[1]) ?? 0;
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, hour, minute);
  }

  Widget _buildForm({
    required bool disableBudgetEdit,
  }) {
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

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimens.md),
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PrimaryTextFormField(
              controller: serviceTitleController,
              label: "Service Title",
              hint: "e.g. Deep Clean 3 bedroom",
              isRequired: true,
              validator: (val) {
                if (val == null || val.trim().isEmpty)
                  return "Service title is required";
                if (val.length > 160) return "Title is too long (max 160)";
                return null;
              },
              maxCharacters: 160,
            ),
            const SizedBox(height: AppDimens.md),
            PrimaryTextFormField(
              controller: serviceDescriptionController,
              label: "Description",
              hint: "e.g. My house is very dirty...",
              maxLines: 4,
              isRequired: true,
              validator: (val) {
                if (val == null || val.trim().isEmpty)
                  return "Description is required";
                if (val.length > 2000)
                  return "Description is too long (max 2000)";
                return null;
              },
              maxCharacters: 2000,
            ),
            const SizedBox(height: AppDimens.md),
            ValueListenableBuilder<String?>(
              valueListenable: _selectedCategoryId,
              builder: (context, categoryId, _) {
                return CustomPaginatedComboBox(
                  labelText: "Category",
                  hintText: "Select Category",
                  selectedValue: _selectedCategoryId.value,
                  isRequired: true,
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
                    _selectedCategoryId.value = selectedItem.value;
                  },
                );
              },
            ),
            const SizedBox(height: AppDimens.md),
            PrimaryTextFormField(
              controller: budgetController,
              label: "Budget",
              isRequired: true,
              enable: !disableBudgetEdit,
              fillColor: AppColors.background,
              suffixIcon: !disableBudgetEdit
                  ? null
                  : const Icon(
                      Icons.lock_outline,
                      color: AppColors.textSecondary,
                      size: 20,
                    ),
              validator: (val) => Validators.budget(val, name: 'Budget'),
            ),
            const SizedBox(height: AppDimens.md),
            ValueListenableBuilder<String>(
              valueListenable: _selectedDuration,
              builder: (context, duration, _) {
                return Column(
                  children: [
                    DropdownTextFormField<String>(
                      label: "Service Duration",
                      isRequired: true,
                      value: duration,
                      items: durationOptions.map((d) {
                        return DropdownMenuItem(
                          value: d,
                          child: Text(
                            d
                                .replaceAll('_', ' ')
                                .split(' ')
                                .map((e) => e[0].toUpperCase() + e.substring(1))
                                .join(' '),
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() {
                          if (val == null) return;
                          _selectedDuration.value = val;
                          if (val == "single_task") {
                            _endDate.value = null;
                          } else if (val == "1_month") {
                            _endDate.value = _startDate.value.add(
                              const Duration(days: 30),
                            );
                          } else if (val == "3_months") {
                            _endDate.value = _startDate.value.add(
                              const Duration(days: 90),
                            );
                          } else if (val == "6_months") {
                            _endDate.value = _startDate.value.add(
                              const Duration(days: 180),
                            );
                          }

                          final parts = _endDate.value!
                              .toIso8601String()
                              .split('T')
                              .first
                              .split('-');
                          if (parts.length == 3) {
                            endDateController.text =
                                "${parts[2]}/${parts[1]}/${parts[0]}";
                          }
                        });
                      },
                      validator: (val) =>
                          val == null ? "Duration is required" : null,
                    ),
                    if (duration != 'single_task') ...[
                      const SizedBox(height: AppDimens.md),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: PrimaryTextFormField(
                              controller: totalHoursController,
                              label: "Total Hours",
                              hint: "e.g. 8",
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'^\d*\.?\d{0,2}'),
                                ),
                              ],
                              isRequired: true,
                              keyboardType: TextInputType.number,
                              validator: (val) {
                                if (val == null || val.trim().isEmpty)
                                  return "Hours required";
                                final hours = double.tryParse(val);
                                if (hours == null) return "Invalid";
                                if (hours <= 0) return "Must be > 0";
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: AppDimens.md),
                          Expanded(
                            child: ValueListenableBuilder<String>(
                              valueListenable: _selectedTotalHoursPeriod,
                              builder: (context, period, _) {
                                return DropdownTextFormField<String>(
                                  label: "Period",
                                  isRequired: true,
                                  value: period,
                                  items: periodOptions.map((p) {
                                    return DropdownMenuItem(
                                      value: p,
                                      child: Text(
                                        p[0].toUpperCase() + p.substring(1),
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (val) =>
                                      _selectedTotalHoursPeriod.value = val!,
                                  validator: (val) =>
                                      val == null ? "Period is required" : null,
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppDimens.md),
                      ValueListenableBuilder<String>(
                        valueListenable: _selectedFrequency,
                        builder: (context, frequency, _) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              DropdownTextFormField<String>(
                                label: "Frequency",
                                isRequired: true,
                                value: frequency,
                                items: frequencyOptions.map((f) {
                                  return DropdownMenuItem(
                                    value: f,
                                    child: Text(
                                      f[0].toUpperCase() + f.substring(1),
                                    ),
                                  );
                                }).toList(),
                                onChanged: (val) =>
                                    _selectedFrequency.value = val!,
                                validator: (val) => val == null
                                    ? "Frequency is required"
                                    : null,
                              ),
                              if (frequency == "custom") ...[
                                const SizedBox(height: AppDimens.md),
                                FormField<List<String>>(
                                  initialValue: _selectedScheduledDays.value,
                                  validator: (val) {
                                    if (val == null || val.isEmpty)
                                      return "Please select at least one scheduled day";
                                    return null;
                                  },
                                  builder: (state) {
                                    return ValueListenableBuilder<List<String>>(
                                      valueListenable: _selectedScheduledDays,
                                      builder: (context, selectedDays, _) {
                                        return MultiSelectChip(
                                          label: "Scheduled Days",
                                          isRequired: true,
                                          options: daysOfWeek
                                              .map(
                                                (day) =>
                                                    day[0].toUpperCase() +
                                                    day.substring(1),
                                              )
                                              .toList(),
                                          selectedValues: selectedDays,
                                          onSelectionChanged: (data) {
                                            _selectedScheduledDays.value = data;
                                            state.didChange(data);
                                          },
                                          errorText: state.errorText,
                                        );
                                      },
                                    );
                                  },
                                ),
                              ],
                            ],
                          );
                        },
                      ),
                    ],
                  ],
                );
              },
            ),
            const SizedBox(height: AppDimens.md),
            Row(
              children: [
                Expanded(
                  child: ValueListenableBuilder<DateTime>(
                    valueListenable: _startDate,
                    builder: (context, date, _) {
                      return CalendarTextFormField(
                        label: "Start Date",
                        controller: startDateController,
                        isRequired: true,
                        firstDate: _startDate.value,
                        onDateSelected: (pickedDate) =>
                            _startDate.value = pickedDate,
                        validator: (val) => (val == null || val.isEmpty)
                            ? "Start date is required"
                            : null,
                      );
                    },
                  ),
                ),
                ValueListenableBuilder<String>(
                  valueListenable: _selectedDuration,
                  builder: (context, duration, _) {
                    if (duration == 'single_task')
                      return const SizedBox.shrink();
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(left: AppDimens.md),
                        child: ValueListenableBuilder<DateTime?>(
                          valueListenable: _endDate,
                          builder: (context, date, _) {
                            return CalendarTextFormField(
                              label: "End Date",
                              controller: endDateController,
                              isRequired: true,
                              onDateSelected: (pickedDate) =>
                                  _endDate.value = pickedDate,
                              validator: (val) => (val == null || val.isEmpty)
                                  ? "End date is required"
                                  : null,
                            );
                          },
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: AppDimens.md),
            ValueListenableBuilder<bool>(
              valueListenable: _isFlexibleTime,
              builder: (context, isFlexible, _) {
                return Column(
                  children: [
                    DropdownTextFormField<bool>(
                      hint: "Select Time Preference",
                      label: "Select Time",
                      isRequired: true,
                      value: isFlexible,
                      items: const [
                        DropdownMenuItem(
                          value: true,
                          child: Text("I am flexible"),
                        ),
                        DropdownMenuItem(
                          value: false,
                          child: Text("Custom Time"),
                        ),
                      ],
                      onChanged: (val) => _isFlexibleTime.value = val!,
                      validator: (val) =>
                          val == null ? "Time preference is required" : null,
                    ),
                    if (!isFlexible) ...[
                      const SizedBox(height: AppDimens.md),
                      Row(
                        crossAxisAlignment: .center,
                        children: [
                          Expanded(
                            child: ValueListenableBuilder<String?>(
                              valueListenable: _startTime,
                              builder: (context, time, _) {
                                return TimePickerFormField(
                                  label: "Start Time",
                                  isRequired: true,
                                  value: _parseTimeString(time),
                                  onChanged: (dt) => _startTime.value =
                                      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}',
                                  validator: (val) =>
                                      (val == null || val.isEmpty)
                                      ? "Start time required"
                                      : null,
                                );
                              },
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8),
                            child: Text("To"),
                          ),
                          Expanded(
                            child: ValueListenableBuilder<String?>(
                              valueListenable: _endTime,
                              builder: (context, time, _) {
                                return TimePickerFormField(
                                  label: "End Time",
                                  isRequired: true,
                                  value: _parseTimeString(time),
                                  onChanged: (dt) => _endTime.value =
                                      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}',
                                  validator: (val) =>
                                      (val == null || val.isEmpty)
                                      ? "End time required"
                                      : null,
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                );
              },
            ),
            const SizedBox(height: AppDimens.md),
            PrimaryTextFormField(
              controller: locationController,
              label: "Location",
              isRequired: true,
              fillColor: AppColors.background,
              validator: (val) => (val == null || val.trim().isEmpty)
                  ? "Location is required"
                  : null,
            ),
            const SizedBox(height: AppDimens.md),
            FormField<List<MultiImagePickerItem>>(
              initialValue: _pickedImages.value,
              // validator: (val) {
              //   if (val == null || val.isEmpty)
              //     return "At least one photo is required";
              //   return null;
              // },
              builder: (state) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MultiImagePicker(
                      label: "Photos",
                      isRequired: false,
                      initialImageUrls: _initialImageUrls,
                      onChanged: (newImages) {
                        _pickedImages.value = newImages;
                        state.didChange(newImages);
                      },
                    ),
                    if (state.hasError)
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text(
                          state.errorText!,
                          style: const TextStyle(
                            color: AppColors.error,
                            fontSize: 12,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: AppDimens.xl),
          ],
        ),
      ),
    );
  }
}
