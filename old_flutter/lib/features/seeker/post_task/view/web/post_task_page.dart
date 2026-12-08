import 'dart:io';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/services/storage_service.dart';
import 'package:service_marketplace_au_frontend/core/services/task_draft_service.dart';
import 'package:service_marketplace_au_frontend/core/utils/file_upload_helper.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/core/utils/validators.dart';
import 'package:service_marketplace_au_frontend/features/landing/model/category_model.dart';
import 'package:service_marketplace_au_frontend/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/seeker/post_task/model/create_job_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/post_task/viewmodel/ai_analysis_provider.dart';
import 'package:service_marketplace_au_frontend/features/seeker/post_task/viewmodel/post_task_provider.dart';
import 'package:service_marketplace_au_frontend/features/seeker/posted_tasks/viewmodel/requested_services_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/storage/model/storage_folder.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_calendar_box.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_clock_box.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_input_box.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/logged_in_nav_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/ai_category_picker.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';
import 'package:service_marketplace_au_frontend/features/seeker/post_task/view/web/dialog/task_preview_dialog.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/side_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/web_nav_bar.dart';

// ─── Service Duration options ─────────────────────────────────────────────────
// single_task  → only Start Date + Select Time (no Frequency/Days)
// other values → Start Date + End Date + Select Time + Frequency (+ Days if custom_day)
const _durationOptions = ['Single Task', '1 Month', '3 Months', '6 Months'];
const _durationValues = ['single_task', '1_month', '3_months', '6_months'];

// ─── Time Mode options ────────────────────────────────────────────────────────
// I am Flexible → no time slot row shown
// Time Slot     → start + end clock pickers appear below
const _timeModeOptions = ['I am Flexible', 'Time Slot'];
const _timeModeValues = ['flexible', 'time_slot'];

// ─── Frequency options ────────────────────────────────────────────────────────
const _frequencyOptions = ['Daily', 'Custom'];
const _frequencyValues = ['daily', 'custom'];

// ─── Period options ───────────────────────────────────────────────────────────
const _periodOptions = ['Weekly', 'Fortnightly', 'Monthly'];
const _periodValues = ['weekly', 'fortnightly', 'monthly'];

// ─── Day labels ───────────────────────────────────────────────────────────────
const _dayLabels = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];
const _dayValues = [
  'monday',
  'tuesday',
  'wednesday',
  'thursday',
  'friday',
  'saturday',
  'sunday',
];

class PostTaskPage extends ConsumerStatefulWidget {
  const PostTaskPage({super.key});

  @override
  ConsumerState<PostTaskPage> createState() => _PostTaskPageState();
}

class _PostTaskPageState extends ConsumerState<PostTaskPage> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _locationController = TextEditingController();
  final _budgetAmountController = TextEditingController();
  final _totalHoursController = TextEditingController();

  // Category
  CategoryItemModel? _selectedCategory;

  // Service Duration
  String _serviceDuration = _durationValues.first;
  bool get _isRecurring => _serviceDuration != 'single_task';

  // Dates
  DateTime? _startDate;
  DateTime? _endDate;

  // Time mode
  String _timeMode = _timeModeValues.first; // 'flexible'
  bool get _showTimeSlot => _timeMode == 'time_slot';
  DateTime? _startTime;
  DateTime? _endTime;

  // Frequency
  String _frequency = _frequencyValues.first;
  bool get _showDays => _frequency == 'custom';

  // Days
  final Set<int> _selectedDays = {};

  // Budget period
  String _budgetPeriod = _periodValues.first;

  // Total hours period
  String _totalHoursPeriod = _periodValues.first;

  // Photos
  final List<JobPhotoRequest> _photos = [];
  bool _isUploadingPhotos = false;
  final _uploadHelper = FileUploadHelper();

  @override
  void initState() {
    super.initState();
    _restoreDraft();
  }

  Future<void> _restoreDraft() async {
    final draft = await TaskDraftService.getLocalDraft();
    if (draft == null || !mounted) return;

    try {
      _titleController.text = draft['title'] as String? ?? '';
      _descController.text = draft['description'] as String? ?? '';
      _locationController.text = draft['location'] as String? ?? '';
      _budgetAmountController.text = draft['budget'] as String? ?? '';
      _totalHoursController.text = draft['totalHours'] as String? ?? '';
      _serviceDuration =
          draft['serviceDuration'] as String? ?? _durationValues.first;
      _timeMode = draft['timeMode'] as String? ?? _timeModeValues.first;
      _frequency = draft['frequency'] as String? ?? _frequencyValues.first;
      _budgetPeriod = draft['budgetPeriod'] as String? ?? _periodValues.first;
      _totalHoursPeriod =
          draft['totalHoursPeriod'] as String? ?? _periodValues.first;
      _selectedDays
        ..clear()
        ..addAll(
          (draft['selectedDays'] as List<dynamic>? ?? []).map(
            (day) => day as int,
          ),
        );

      final startDate = draft['startDate'] as String?;
      final endDate = draft['endDate'] as String?;
      final startTime = draft['startTime'] as String?;
      final endTime = draft['endTime'] as String?;
      _startDate = startDate == null ? null : DateTime.tryParse(startDate);
      _endDate = endDate == null ? null : DateTime.tryParse(endDate);
      _startTime = startTime == null ? null : DateTime.tryParse(startTime);
      _endTime = endTime == null ? null : DateTime.tryParse(endTime);

      final categoryId = draft['categoryId'] as String?;
      final categoryName = draft['categoryName'] as String?;
      if (categoryId != null && categoryName != null) {
        _selectedCategory = CategoryItemModel(
          value: categoryId,
          level: categoryName,
        );
      }

      _photos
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
      setState(() {});
    } on FormatException {
      await TaskDraftService.clearLocalDraft();
    } catch (_) {
      await TaskDraftService.clearLocalDraft();
    }
  }

  Future<void> _saveDraft() async {
    final draft = {
      'title': _titleController.text,
      'description': _descController.text,
      'location': _locationController.text,
      'budget': _budgetAmountController.text,
      'totalHours': _totalHoursController.text,
      'serviceDuration': _serviceDuration,
      'timeMode': _timeMode,
      'frequency': _frequency,
      'budgetPeriod': _budgetPeriod,
      'totalHoursPeriod': _totalHoursPeriod,
      'selectedDays': _selectedDays.toList(),
      'startDate': _startDate?.toIso8601String(),
      'endDate': _endDate?.toIso8601String(),
      'startTime': _startTime?.toIso8601String(),
      'endTime': _endTime?.toIso8601String(),
      'categoryId': _selectedCategory?.value,
      'categoryName': _selectedCategory?.level,
      'photos': _photos
          .map(
            (photo) => {
              'fileUrl': photo.fileUrl,
              'sortOrder': photo.sortOrder,
              'fileName': photo.fileName,
              'previewBytes': photo.previewBytes == null
                  ? null
                  : base64Encode(photo.previewBytes!),
            },
          )
          .toList(),
    };
    await TaskDraftService.saveLocalDraft(draft);
  }

  Future<void> _clearDraft() async {
    await TaskDraftService.clearLocalDraft();
  }

  void _onAiIconTap() {
    final text = _descController.text.trim();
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

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _locationController.dispose();
    _budgetAmountController.dispose();
    _totalHoursController.dispose();
    super.dispose();
  }

  /// Validates the form, then shows the preview dialog.
  /// If the user confirms, calls [_doCreateJob].
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final aiState = ref.read(aiAnalysisProvider);
    final categoryId = aiState.selected?.id ?? _selectedCategory?.value;
    if (categoryId == null) {
      _showError('Please select a category.');
      return;
    }
    if (_titleController.text.isEmpty) {
      _showError('Please write the title.');
      return;
    }
    if (_descController.text.isEmpty) {
      _showError('Please write the description.');
      return;
    }
    if (_startDate == null) {
      _showError('Please select a start date.');
      return;
    }
    // Recurring-specific: end date required
    if (_isRecurring && _endDate == null) {
      _showError('Please select an end date.');
      return;
    }

    // Time slot: both times required
    if (_showTimeSlot && (_startTime == null || _endTime == null)) {
      _showError('Please select both start and end times.');
      return;
    }

    // Custom day frequency: at least one day required
    if (_showDays && _selectedDays.isEmpty) {
      _showError('Please select at least one day.');
      return;
    }

    final budgetRaw = double.tryParse(_budgetAmountController.text.trim()) ?? 0;
    final budgetError = Validators.budget(_budgetAmountController.text);

    if (budgetError != null) {
      _showError(budgetError);
      return;
    }

    double? totalHoursRaw;
    if (_isRecurring) {
      totalHoursRaw = double.tryParse(_totalHoursController.text.trim());
      if (totalHoursRaw == null) {
        _showError('Please enter a valid total hours amount.');
        return;
      }
    }

    final request = CreateJobRequest(
      title: _titleController.text.trim(),
      description: _descController.text.trim(),
      categoryId: categoryId,
      locationText: _locationController.text.trim(),
      serviceDuration: _serviceDuration,
      startDate: DateFormat('yyyy-MM-dd').format(_startDate!),
      endDate: (_isRecurring && _endDate != null)
          ? DateFormat('yyyy-MM-dd').format(_endDate!)
          : null,
      isFlexibleTime: !_showTimeSlot,
      startTime: _showTimeSlot && _startTime != null
          ? DateFormat('HH:mm').format(_startTime!)
          : null,
      endTime: _showTimeSlot && _endTime != null
          ? DateFormat('HH:mm').format(_endTime!)
          : null,
      frequency: _isRecurring ? _frequency : null,
      scheduledDays: _showDays
          ? _selectedDays.map((i) => _dayValues[i]).toList()
          : [],
      budgetPrice: budgetRaw,
      budgetPeriod: _isRecurring ? _budgetPeriod : null,
      totalHours: _isRecurring ? totalHoursRaw : null,
      totalHoursPeriod: _isRecurring ? _totalHoursPeriod : null,
      photos: _photos,
    );

    // ── Build display labels for the preview ──────────────────────────────
    final categoryName =
        aiState.selected?.label ?? _selectedCategory?.level ?? '';
    final durationIdx = _durationValues.indexOf(_serviceDuration);
    final durationLabel = durationIdx >= 0
        ? _durationOptions[durationIdx]
        : _serviceDuration;
    final dateLabel = _buildDateLabel();
    final budgetLabel = '\$$budgetRaw';

    if (!mounted) return;
    final confirmed = await showTaskPreviewDialog(
      context,
      title: request.title,
      location: request.locationText,
      category: categoryName,
      duration: durationLabel,
      dateLabel: dateLabel,
      budget: budgetLabel,
      description: request.description,
      photos: _photos,
    );

    if (confirmed == true && mounted) {
      final isAuthenticated =
          ref.read(authViewmodelProvider).value?.isAuthenticated ?? false;
      if (!isAuthenticated) {
        await _saveDraft();
        await StorageService.savePendingPostAuthRedirect(
          RouteNames.postTask,
          role: AppConstants.roleSeeker,
        );
        final redirectTo = Uri.encodeComponent(RouteNames.postTask);
        if (!mounted) return;
        context.go(
          '${RouteNames.login}?redirectTo=$redirectTo&initialRole=seeker',
        );
        return;
      }
      await _doCreateJob(request);
    }
  }

  /// Returns the end date auto-calculated from [start] based on the selected
  /// service duration, or null for single-task / unrecognised values.
  DateTime? _autoEndDate(DateTime start) {
    switch (_serviceDuration) {
      case '1_month':
        return DateTime(start.year, start.month + 1, start.day);
      case '3_months':
        return DateTime(start.year, start.month + 3, start.day);
      case '6_months':
        return DateTime(start.year, start.month + 6, start.day);
      default:
        return null;
    }
  }

  /// Builds a human-readable date string for the preview, e.g.
  /// "From 10 Jun" or "From 10 Jun – 30 Jun · Fri, Sat".
  String _buildDateLabel() {
    if (_startDate == null) return '';
    final start = DateFormat('d MMM').format(_startDate!);
    if (!_isRecurring || _endDate == null) return 'From $start';
    final end = DateFormat('d MMM').format(_endDate!);
    if (!_showDays || _selectedDays.isEmpty) return 'From $start – $end';
    final sortedDays = _selectedDays.toList()..sort();
    final days = sortedDays
        .map((i) => _dayLabels[i].substring(0, 3))
        .join(', ');
    return 'From $start – $end · $days';
  }

  /// Uploads any pending photos then calls the post task API.
  Future<void> _doCreateJob(CreateJobRequest request) async {
    // ── 1. Upload pending photos ──────────────────────────────────────────────
    final pendingPhotos = _photos
        .where((p) => p.fileUrl.isEmpty && p.previewBytes != null)
        .toList();

    List<JobPhotoRequest> finalPhotos = List.of(_photos);

    if (pendingPhotos.isNotEmpty) {
      setState(() => _isUploadingPhotos = true);
      try {
        final rawFiles = pendingPhotos
            .map(
              (p) => (
                bytes: Uint8List.fromList(p.previewBytes!),
                fileName: p.fileName ?? 'photo.jpg',
              ),
            )
            .toList();

        final uploaded = await _uploadHelper.uploadRawFiles(
          files: rawFiles,
          folder: StorageFolder.jobs,
        );

        int uploadIdx = 0;
        finalPhotos = _photos.map((p) {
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
      } on DioException catch (e) {
        if (!mounted) return;
        String message = e.response?.data['message'] ?? "Photo upload failed";
        _showError(message);
        setState(() => _isUploadingPhotos = false);
        return;
      } catch (e) {
        if (mounted) _showError('Photo upload failed: $e');
        if (mounted) setState(() => _isUploadingPhotos = false);
        return;
      }
      if (mounted) setState(() => _isUploadingPhotos = false);
    }

    // ── 2. Call post task API with try-catch ─────────────────────────────
    final requestWithPhotos = CreateJobRequest(
      title: request.title,
      description: request.description,
      categoryId: request.categoryId,
      locationText: request.locationText,
      serviceDuration: request.serviceDuration,
      startDate: request.startDate,
      endDate: request.endDate,
      isFlexibleTime: request.isFlexibleTime,
      startTime: request.startTime,
      endTime: request.endTime,
      frequency: request.frequency,
      scheduledDays: request.scheduledDays,
      budgetPrice: request.budgetPrice,
      budgetPeriod: request.budgetPeriod,
      totalHours: request.totalHours,
      totalHoursPeriod: request.totalHoursPeriod,
      photos: finalPhotos,
    );

    try {
      final success = await ref
          .read(postTaskProvider.notifier)
          .createJob(requestWithPhotos);

      if (success && mounted) {
        await _clearDraft();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Your job has been posted successfully!'),
            backgroundColor: AppColors.success,
            duration: Duration(seconds: 2),
          ),
        );
        await Future.delayed(const Duration(seconds: 2));
        await ref
            .read(paginatedRequestedServicesProvider('requested').notifier)
            .refresh();
        if (mounted) context.go(RouteNames.seekerServices);
      }
    } on DioException catch (e) {
      if (!mounted) return;
      String message = e.response?.data['message'] ?? "Failed to post job";
      _showError(message);
    } catch (e) {
      if (!mounted) return;
      _showError("An unexpected error occurred: $e");
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AppColors.error),
    );
  }

  @override
  Widget build(BuildContext context) {
    final postState = ref.watch(postTaskProvider);
    final isLoading = postState.status == PostTaskStatus.loading;
    final aiState = ref.watch(aiAnalysisProvider);
    final isAuthenticated =
        ref.watch(authViewmodelProvider).value?.isAuthenticated ?? false;

    ref.listen(postTaskProvider, (_, next) {
      if (next.status == PostTaskStatus.failure && next.errorMessage != null) {
        _showError(next.errorMessage!);
      }
    });

    ref.listen(aiAnalysisProvider, (prev, next) {
      if (next.selected != null && prev?.selected != next.selected) {
        if (_selectedCategory != null) {
          setState(() => _selectedCategory = null);
        }
      }
    });

    final isMobileOrTablet = LayoutUtils.isMobileOrTablet(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final currentLocation = GoRouterState.of(context).uri.path;

    final mainSidebar = Sidebar(
      currentLocation: currentLocation,
      items: [
        if (isMobileOrTablet)
          SidebarItem(
            'Request a Service',
            "assets/icons/ros_icon.svg",
            RouteNames.postTask,
          ),
        ...AppConstants.seekerSidebarItems,
      ],

      isMobileOrTablet: isMobileOrTablet,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      drawer: isMobileOrTablet
          ? Drawer(
              elevation: 0,
              shape: const RoundedRectangleBorder(),
              width: screenWidth,
              child: mainSidebar,
            )
          : null,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Nav bar ──────────────────────────────────────────────────────
            Builder(
              builder: (innerContext) {
                return isAuthenticated
                    ? LoggedInNavBar(
                        role: NavBarRole.seeker,
                        onMenuPressed: () {
                          Scaffold.of(innerContext).openDrawer();
                        },
                      )
                    : WebNavBar(
                        hideRequestService: true,
                        onMenuPressed: () {
                          Scaffold.of(innerContext).openDrawer();
                        },
                      );
              },
            ),

            // ── Form area ────────────────────────────────────────────────────
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: (isMobileOrTablet)
                    ? AppDimens.md
                    : AppDimens.pageHPadding,
                vertical: (isMobileOrTablet) ? AppDimens.lg : AppDimens.xl,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 780),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Page header ──────────────────────────────────────
                        const Text(
                          'Request for Service',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: AppDimens.xs),
                        const Text(
                          'Describe what you need done and let providers come to you.',
                          style: TextStyle(
                            fontSize: AppDimens.fontMd,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: AppDimens.xl),

                        // ── Form card ────────────────────────────────────────
                        (isMobileOrTablet)
                            ? _ServiceForm(aiState)
                            : _FormCard(child: _ServiceForm(aiState)),

                        const SizedBox(height: AppDimens.xl),

                        // ── Action buttons ────────────────────────────────────
                        Flex(
                          direction: !isMobileOrTablet
                              ? Axis.horizontal
                              : Axis.vertical,
                          mainAxisAlignment: !isMobileOrTablet
                              ? MainAxisAlignment.spaceBetween
                              : MainAxisAlignment.start,
                          crossAxisAlignment: !isMobileOrTablet
                              ? CrossAxisAlignment.center
                              : CrossAxisAlignment
                                    .stretch, // Ensures buttons fill width on mobile
                          children: [
                            // --- Cancel Button ---
                            if (!isMobileOrTablet)
                              PrimaryButton(
                                width: 140,
                                label: 'Cancel',
                                isOutlined: true,
                                onPressed: () => context.go(
                                  isAuthenticated
                                      ? RouteNames.seekerHome
                                      : RouteNames.landing,
                                ),
                              ),

                            // Spacer between stacked items on mobile
                            if (isMobileOrTablet) ...[
                              PrimaryButton(
                                label: 'Cancel',
                                isOutlined: true,
                                onPressed: () => context.go(
                                  isAuthenticated
                                      ? RouteNames.seekerHome
                                      : RouteNames.landing,
                                ),
                              ),
                              const SizedBox(height: 16),
                            ],

                            // --- Preview Request Button ---
                            if (!isMobileOrTablet)
                              PrimaryButton(
                                width: 220,
                                label: 'Preview Request',
                                postIcon: Icons.arrow_forward_ios_rounded,
                                isLoading: isLoading || _isUploadingPhotos,
                                onPressed: (isLoading || _isUploadingPhotos)
                                    ? () {}
                                    : _submit,
                              )
                            else
                              PrimaryButton(
                                label: 'Preview Request',
                                postIcon: Icons.arrow_forward_ios_rounded,
                                isLoading: isLoading || _isUploadingPhotos,
                                onPressed: (isLoading || _isUploadingPhotos)
                                    ? () {}
                                    : _submit,
                              ),
                          ],
                        ),

                        const SizedBox(height: AppDimens.xl3),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // ── Footer ────────────────────────────────────────────────────────
          ],
        ),
      ),
    );
  }

  Widget _ServiceForm(AiAnalysisState aiState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Service Title
        const _FieldLabel(label: 'Service Title', isRequired: true),
        const SizedBox(height: AppDimens.smMd),
        CustomInputBox(
          controller: _titleController,
          hintText: 'e.g. Deep Clean 3 bedroom',
          border: const BorderSide(color: AppColors.cardBorder),
          maxCharacters: 160,
        ),
        const SizedBox(height: AppDimens.lg),

        // Description
        const _FieldLabel(label: 'Description', isRequired: true),
        const SizedBox(height: AppDimens.smMd),
        CustomInputBox(
          controller: _descController,
          hintText: 'My house is very dirty and I want to get it dirt free.',
          maxLines: 4,
          maxCharacters: 2000,
          border: const BorderSide(color: AppColors.cardBorder),
        ),
        const SizedBox(height: AppDimens.lg),

        // Category
        const _FieldLabel(label: 'Category', isRequired: true),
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
                ref.read(aiAnalysisProvider.notifier).selectCategory(cat);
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
                  ref.read(aiAnalysisProvider.notifier).selectCategory(cat);
                  if (_selectedCategory != null) {
                    setState(() => _selectedCategory = null);
                  }
                },
                onBackendSelected: (cat) {
                  ref.read(aiAnalysisProvider.notifier).clearSelection();
                  setState(() => _selectedCategory = cat);
                },
              ),
            ),
          ],
        ),
        AiCategoryHelperHint(aiState: aiState),
        const SizedBox(height: AppDimens.lg),

        // Service Duration
        const _FieldLabel(label: 'Service Duration', isRequired: true),
        const SizedBox(height: AppDimens.smMd),
        _StyledDropdown(
          value: _serviceDuration,
          options: _durationOptions,
          values: _durationValues,
          onChanged: (v) => setState(() {
            _serviceDuration = v;
            // Recalculate end date if start is already set
            _endDate = _startDate != null ? _autoEndDate(_startDate!) : null;
            _frequency = _frequencyValues.first;
            _selectedDays.clear();
            // Recurring jobs require start/end times —
            // auto-switch to Time Slot mode
            if (v != 'single_task') {
              _timeMode = 'time_slot';
            } else {
              _timeMode = _timeModeValues.first;
              _startTime = null;
              _endTime = null;
            }
          }),
        ),
        const SizedBox(height: AppDimens.lg),

        // ── Date fields ──────────────────────────────────
        // Single task → single "Select Date" picker
        // Recurring   → Start Date + End Date side-by-side
        if (!_isRecurring) ...[
          const _FieldLabel(label: 'Select Date', isRequired: true),
          const SizedBox(height: AppDimens.smMd),
          CustomCalendarBox(
            value: _startDate,
            border: const BorderSide(color: AppColors.cardBorder),
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.smMd,
              vertical: AppDimens.md,
            ),
            onChanged: (d) => setState(() {
              _startDate = d;
            }),
          ),
        ] else ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _FieldLabel(label: 'Start Date', isRequired: true),
                    const SizedBox(height: AppDimens.smMd),
                    CustomCalendarBox(
                      value: _startDate,
                      border: const BorderSide(color: AppColors.cardBorder),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimens.smMd,
                        vertical: AppDimens.md,
                      ),
                      onChanged: (d) => setState(() {
                        _startDate = d;
                        _endDate = _autoEndDate(d);
                      }),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppDimens.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _FieldLabel(label: 'End Date', isRequired: true),
                    const SizedBox(height: AppDimens.smMd),
                    CustomCalendarBox(
                      value: _endDate,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimens.smMd,
                        vertical: AppDimens.md,
                      ),
                      border: const BorderSide(color: AppColors.cardBorder),
                      onChanged: (d) => setState(() => _endDate = d),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: AppDimens.lg),

        // ── Select Time dropdown ──────────────────────────
        const _FieldLabel(label: 'Select Time', isRequired: true),
        const SizedBox(height: AppDimens.smMd),
        _StyledDropdown(
          value: _timeMode,
          options: _timeModeOptions,
          values: _timeModeValues,
          onChanged: (v) => setState(() {
            _timeMode = v;
            _startTime = null;
            _endTime = null;
          }),
        ),

        // Time slot row — only when "Time Slot" selected
        if (_showTimeSlot) ...[
          const SizedBox(height: AppDimens.md),
          Row(
            children: [
              Expanded(
                child: CustomClockBox(
                  hintText: '11:00 AM',
                  value: _startTime,
                  border: const BorderSide(color: AppColors.cardBorder),
                  onChanged: (t) => setState(() => _startTime = t),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppDimens.md),
                child: const Text(
                  'To',
                  style: TextStyle(
                    fontSize: AppDimens.fontMd,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              Expanded(
                child: CustomClockBox(
                  hintText: '03:00 PM',
                  value: _endTime,
                  border: const BorderSide(color: AppColors.cardBorder),
                  onChanged: (t) => setState(() => _endTime = t),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: AppDimens.lg),

        // ── Frequency (recurring only) ────────────────────
        if (_isRecurring) ...[
          const _FieldLabel(label: 'Frequency', isRequired: true),
          const SizedBox(height: AppDimens.smMd),
          _StyledDropdown(
            value: _frequency,
            options: _frequencyOptions,
            values: _frequencyValues,
            onChanged: (v) => setState(() {
              _frequency = v;
              _selectedDays.clear();
            }),
          ),
          const SizedBox(height: AppDimens.lg),

          // Days — only when Custom Day is selected
          if (_showDays) ...[
            const _FieldLabel(label: 'Days', isRequired: true),
            const SizedBox(height: AppDimens.smMd),
            _DaySelector(
              selected: _selectedDays,
              onToggle: (i) => setState(() {
                _selectedDays.contains(i)
                    ? _selectedDays.remove(i)
                    : _selectedDays.add(i);
              }),
            ),
            const SizedBox(height: AppDimens.lg),
          ],
        ],

        // ── Total Hours (recurring only) ─────────────────
        if (_isRecurring) ...[
          const _FieldLabel(label: 'Total Hours', isRequired: true),
          const SizedBox(height: AppDimens.smMd),
          _PeriodAmountRow(
            period: _totalHoursPeriod,
            amountController: _totalHoursController,
            amountHint: '16 hours',
            onPeriodChanged: (v) => setState(() => _totalHoursPeriod = v),
          ),
          const SizedBox(height: AppDimens.lg),
        ],

        // ── Budget ────────────────────────────────────────
        const _FieldLabel(label: 'Budget', isRequired: true),
        const SizedBox(height: AppDimens.smMd),
        if (_isRecurring)
          _PeriodAmountRow(
            period: _budgetPeriod,
            amountController: _budgetAmountController,
            amountHint: '\$120',
            onPeriodChanged: (v) => setState(() => _budgetPeriod = v),
            // validator: (v) => Validators.positiveNumber(v, 'Budget'),
          )
        else
          CustomInputBox(
            controller: _budgetAmountController,
            hintText: '\$120',
            regex: r'^\d*\.?\d{0,2}$',
            border: const BorderSide(color: AppColors.cardBorder),
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.smMd,
              vertical: AppDimens.md,
            ),
          ),
        const SizedBox(height: AppDimens.lg),

        // ── Location ──────────────────────────────────────
        const _FieldLabel(label: 'Location', isRequired: true),
        const SizedBox(height: AppDimens.smMd),
        CustomInputBox(
          controller: _locationController,
          hintText: 'e.g. Surry Hills, NSW',
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.smMd,
            vertical: AppDimens.md,
          ),
          border: const BorderSide(color: AppColors.cardBorder),
        ),
        const SizedBox(height: AppDimens.lg),

        // ── Photos ────────────────────────────────────────
        const _FieldLabel(label: 'Photos'),
        const SizedBox(height: AppDimens.smMd),
        _PhotoUploadSection(
          photos: _photos,
          onAdd: (p) => setState(() => _photos.add(p)),
          onRemove: (i) => setState(() => _photos.removeAt(i)),
          onUploadingChanged: (uploading) =>
              setState(() => _isUploadingPhotos = uploading),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Styled dropdown — matches input field look (bordered, same height)
// ─────────────────────────────────────────────────────────────────────────────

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
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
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

// ─────────────────────────────────────────────────────────────────────────────
// Period + amount row  (Total Hours / Budget)
// ─────────────────────────────────────────────────────────────────────────────

class _PeriodAmountRow extends StatelessWidget {
  final String period;
  final TextEditingController amountController;
  final String amountHint;
  final ValueChanged<String> onPeriodChanged;
  final FormFieldValidator<String>? validator;

  const _PeriodAmountRow({
    required this.period,
    required this.amountController,
    required this.amountHint,
    required this.onPeriodChanged,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 160,
          height: AppDimens.inputHeight,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: AppDimens.smMd),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppDimens.radiusMd),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                value: period,
                dropdownColor: AppColors.surface,
                style: const TextStyle(
                  fontSize: AppDimens.fontMd,
                  color: AppColors.textPrimary,
                ),
                items: List.generate(_periodOptions.length, (i) {
                  return DropdownMenuItem<String>(
                    value: _periodValues[i],
                    child: Text(_periodOptions[i]),
                  );
                }),
                onChanged: (v) {
                  if (v != null) onPeriodChanged(v);
                },
              ),
            ),
          ),
        ),
        const SizedBox(width: AppDimens.md),
        Expanded(
          child: SizedBox(
            height: AppDimens.inputHeight,
            child: TextFormField(
              controller: amountController,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
              ],
              validator: validator,
              style: const TextStyle(
                fontSize: AppDimens.fontMd,
                color: AppColors.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: amountHint,
                hintStyle: const TextStyle(
                  color: AppColors.textHint,
                  fontSize: AppDimens.fontMd,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.smMd,
                  vertical: AppDimens.md,
                ),
                filled: true,
                fillColor: AppColors.background,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                  borderSide: const BorderSide(color: AppColors.cardBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                  borderSide: const BorderSide(color: AppColors.cardBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                  borderSide: const BorderSide(color: AppColors.primary),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Day selector — animated toggle chips (Mon–Sun)
// ─────────────────────────────────────────────────────────────────────────────

class _DaySelector extends StatelessWidget {
  final Set<int> selected;
  final ValueChanged<int> onToggle;

  const _DaySelector({required this.selected, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppDimens.sm,
      runSpacing: AppDimens.sm,
      children: List.generate(_dayLabels.length, (i) {
        final isOn = selected.contains(i);
        return GestureDetector(
          onTap: () => onToggle(i),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.md,
              vertical: AppDimens.smMd,
            ),
            decoration: BoxDecoration(
              color: isOn ? AppColors.primary : AppColors.surface,
              borderRadius: BorderRadius.circular(AppDimens.radiusMd),
              border: Border.all(
                color: isOn ? AppColors.primary : AppColors.cardBorder,
              ),
            ),
            child: Text(
              _dayLabels[i],
              style: TextStyle(
                fontSize: AppDimens.fontMd,
                fontWeight: FontWeight.w500,
                color: isOn ? Colors.white : AppColors.textPrimary,
              ),
            ),
          ),
        );
      }),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Photo upload section
// ─────────────────────────────────────────────────────────────────────────────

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
            padding: const EdgeInsets.symmetric(vertical: AppDimens.xl3),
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
                        'Max 50 MB file are allowed',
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

// ─────────────────────────────────────────────────────────────────────────────
// Single photo tile — thumbnail + file name + delete button
// ─────────────────────────────────────────────────────────────────────────────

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

class _FieldLabel extends StatelessWidget {
  final String label;
  final bool isRequired;

  const _FieldLabel({required this.label, this.isRequired = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: AppDimens.fontMd,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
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

// ─────────────────────────────────────────────────────────────────────────────
// Form card wrapper
// ─────────────────────────────────────────────────────────────────────────────

class _FormCard extends StatelessWidget {
  final Widget child;

  const _FormCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimens.xl),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}
