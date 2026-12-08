import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/seeker/report/model/get_reportable_provider_list/get_reportable_provider_list_request.dart';
import 'package:dio/dio.dart';
import 'package:service_marketplace_au_frontend/features/seeker/report/model/post_submit_report/post_submit_report_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/report/viewmodel/report_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/seeker/report/model/get_reportable_provider_list/get_reportable_provider_list_response_data.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_combo_box.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_input_box.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/dialog/dialog_header.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

class _ReportReasonItem {
  final String label;
  final String value;
  const _ReportReasonItem({required this.label, required this.value});
}

Future<bool?> showReportDialog(
  BuildContext context, {
  required bool isFromSeekerSide,
}) {
  return showDialog<bool>(
    context: context,
    builder: (_) => ReportDialog(isFromSeekerSide: isFromSeekerSide),
  );
}

class ReportDialog extends StatefulWidget {
  final bool isFromSeekerSide;
  const ReportDialog({super.key, required this.isFromSeekerSide});

  @override
  State<ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends State<ReportDialog> {
  String? _selectedReportableUserId;
  String? _selectedReportReason;
  final TextEditingController _descriptionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Rebuild the dialog when description changes to update validation and the submit request
    _descriptionController.addListener(() => setState(() {}));
  }

  final List<_ReportReasonItem> _reportReasons = const [
    _ReportReasonItem(label: 'Abuse', value: 'abuse'),
    _ReportReasonItem(label: 'Fraud', value: 'fraud'),
    _ReportReasonItem(label: 'Spam', value: 'spam'),
    _ReportReasonItem(label: 'Harassment', value: 'harassment'),
    _ReportReasonItem(
      label: 'Suspicious Activity',
      value: 'suspicious_activity',
    ),
    _ReportReasonItem(label: 'Other', value: 'other'),
  ];

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.background,
      insetPadding: const EdgeInsets.symmetric(horizontal: AppDimens.mdLg),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
      ),
      child: IntrinsicHeight(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: 400,
            maxWidth: 512,
            maxHeight: 720,
          ),
          child: Container(
            padding: const EdgeInsets.all(AppDimens.lg),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                DialogHeader(
                  title: "Report",
                  showDivider: true,
                  showSubtitle: true,
                  subtitle:
                      "Submit a confidential report to help us keep the community safe.",
                ),
                const SizedBox(height: AppDimens.mdLg),
                Expanded(
                  child: _ReportForm(
                    isFromSeekerSide: widget.isFromSeekerSide,
                    selectedReportableUserId: _selectedReportableUserId,
                    onReportableUserChanged: (value) {
                      setState(() {
                        _selectedReportableUserId = value;
                      });
                    },
                    selectedReportReason: _selectedReportReason,
                    onReportReasonChanged: (value) {
                      setState(() {
                        _selectedReportReason = value;
                      });
                    },
                    descriptionController: _descriptionController,
                    reportReasons: _reportReasons,
                  ),
                ),
                const SizedBox(height: AppDimens.mdLg),
                _Actions(
                  selectedUserId: _selectedReportableUserId,
                  selectedReason: _selectedReportReason,
                  description: _descriptionController.text,
                  isFormValid:
                      _selectedReportableUserId != null &&
                      _selectedReportReason != null &&
                      _descriptionController.text.trim().isNotEmpty,
                  onValidationFailed: () {
                    String message = 'Please fill all fields.';
                    if (_selectedReportableUserId == null)
                      message = 'Please select a user.';
                    else if (_selectedReportReason == null)
                      message = 'Please select a reason.';
                    else if (_descriptionController.text.trim().isEmpty)
                      message = 'Please provide a description.';

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(message),
                        backgroundColor: AppColors.error,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }
}

class _ReportForm extends ConsumerWidget {
  final bool isFromSeekerSide;
  final String? selectedReportableUserId;
  final ValueChanged<String?> onReportableUserChanged;
  final String? selectedReportReason;
  final ValueChanged<String?> onReportReasonChanged;
  final TextEditingController descriptionController;
  final List<_ReportReasonItem> reportReasons;

  const _ReportForm({
    required this.isFromSeekerSide,
    required this.selectedReportableUserId,
    required this.onReportableUserChanged,
    required this.selectedReportReason,
    required this.onReportReasonChanged,
    required this.descriptionController,
    required this.reportReasons,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportableUsersAsyncValue = ref.watch(
      reportableUsersProvider(
        GetReportableUsersListRequest(
          // Make it const
          page: 1,
          limit: AppConstants.defaultLimitSize,
          sortBy: 'createdAt',
          order: 'DESC',
        ),
      ),
    );

    // Convert the String Reason back to an index for CustomComboBox
    final reasonIndex = reportReasons.indexWhere(
      (r) => r.value == selectedReportReason,
    );

    return SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          reportableUsersAsyncValue.when(
            data: (response) {
              final List<GetReportableProviderListResponseData> users =
                  response.data;

              if (users.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppDimens.sm),
                  child: Text(
                    "No users found to report.",
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                );
              }

              final items = users
                  .map(
                    (e) =>
                        DropdownMenuItem(value: e.value, child: Text(e.label)),
                  )
                  .toList();

              // Convert the String ID back to an index for CustomComboBox
              final selectedIndex = users.indexWhere(
                (u) => u.value == selectedReportableUserId,
              );

              return CustomComboBox(
                labelText: "Select ${isFromSeekerSide ? "Provider" : "Seeker"}",
                hintText: "Select ${isFromSeekerSide ? "Provider" : "Seeker"}",
                items: items,
                selectedIndex: selectedIndex,
                onChanged: (index) =>
                    onReportableUserChanged(users[index].value),
              );
            },
            loading: () => const LinearProgressIndicator(),
            error: (error, stack) => Text('Error loading users: $error'),
          ),
          const SizedBox(height: AppDimens.md),
          CustomComboBox(
            labelText: "Reason for report",
            hintText: "Select Reason",
            items: reportReasons
                .map(
                  (e) => DropdownMenuItem(value: e.value, child: Text(e.label)),
                )
                .toList(),
            selectedIndex: reasonIndex,
            onChanged: (index) =>
                onReportReasonChanged(reportReasons[index].value),
          ),
          const SizedBox(height: AppDimens.md),
          CustomInputBox(
            controller: descriptionController,
            labelText: "Description",
            hintText: "Explain the issue in detail...",
            maxLines: 5,
          ),
        ],
      ),
    );
  }
}

class _Actions extends ConsumerWidget {
  final String? selectedUserId;
  final String? selectedReason;
  final String description;
  final bool isFormValid;
  final VoidCallback onValidationFailed;

  const _Actions({
    required this.selectedUserId,
    required this.selectedReason,
    required this.description,
    required this.isFormValid,
    required this.onValidationFailed,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportViewModelState = ref.watch(reportViewModelProvider);

    ref.listen<AsyncValue<void>>(reportViewModelProvider, (previous, next) {
      if (next.hasError && !next.isLoading) {
        String errorMessage = 'Error submitting report: ${next.error}';

        // Handle DioException to extract backend error messages
        final error = next.error;
        if (error is DioException && error.response?.statusCode == 400) {
          final apiMessage = error.response?.data?['message'];
          if (apiMessage is String) {
            errorMessage = apiMessage;
          } else if (apiMessage is List && apiMessage.isNotEmpty) {
            // Join list messages (like validation arrays) with a comma
            errorMessage = apiMessage.join(', ');
          }
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: AppColors.error,
          ),
        );
      } else if (next is AsyncData &&
          !next.isLoading &&
          previous?.isLoading == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Report submitted successfully!'),
            backgroundColor: AppColors.success,
          ),
        );
        context.pop(true); // Pop the dialog on success
      }
    });

    return PrimaryButton(
      height: 40,
      label: "Submit Report",
      onPressed: reportViewModelState.isLoading || !isFormValid
          ? () {
              if (!isFormValid) {
                onValidationFailed();
              }
            }
          : () async {
              try {
                final request = PostSubmitReportRequest(
                  subjectUserId: selectedUserId!,
                  reportKind: selectedReason!,
                  description: description,
                  attachments: [],
                );

                await ref
                    .read(reportViewModelProvider.notifier)
                    .submitReport(request: request);
              } on DioException catch (e) {
                String message =
                    e.response?.data['message'] ?? "Something went wrong";
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(message),
                    backgroundColor: Colors.redAccent,
                  ),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(e.toString()),
                    backgroundColor: Colors.redAccent,
                  ),
                );
              }
            },
      postIcon: Icons.arrow_forward_ios_rounded,
      isLoading: reportViewModelState.isLoading,
    );
  }
}
