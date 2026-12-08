import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/admin/reports/model/get_report_detail/get_report_detail_response_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/reports/viewmodel/report_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/status_widget.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/dialog/dialog_header.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';
import 'package:service_marketplace_au_frontend/features/admin/reports/view/web/dialog/report_action_dialog.dart';

Future<void> showAdminReportDetailDialog(
  BuildContext context, {
  required String reportID,
}) {
  return showDialog(
    context: context,
    builder: (dialogContext) => AdminReportDetailDialog(reportID: reportID),
  );
}

class AdminReportDetailDialog extends StatefulWidget {
  final String reportID;

  const AdminReportDetailDialog({super.key, required this.reportID});

  @override
  State<AdminReportDetailDialog> createState() =>
      _AdminReportDetailDialogState();
}

class _AdminReportDetailDialogState extends State<AdminReportDetailDialog> {
  final TextEditingController _warningMessageController =
      TextEditingController();
  final TextEditingController _suspensionReasonController =
      TextEditingController();

  @override
  void dispose() {
    _warningMessageController.dispose();
    _suspensionReasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) {
        return Dialog(
          backgroundColor: AppColors.background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimens.radiusLg),
          ),
          insetPadding: const EdgeInsets.symmetric(
            vertical: AppDimens.appBarHeight,
          ),
          child: FutureBuilder<GetReportDetailResponse>(
            future: ref
                .read(reportPageViewModelProvider.notifier)
                .fetchReportDetail(widget.reportID),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SizedBox(
                  height: 300,
                  width: 600,
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              if (snapshot.hasError) {
                return Padding(
                  padding: const EdgeInsets.all(AppDimens.md),
                  child: Text(
                    'Error loading report details: ${snapshot.error}',
                  ),
                );
              }

              final reportDetail = snapshot.data!.data;

              return Container(
                width: 630,
                padding: const EdgeInsets.all(AppDimens.md),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const DialogHeader(title: "Report Details"),
                    const SizedBox(height: AppDimens.md),
                    if (reportDetail.actionTaken == "warning_sent")
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppDimens.sm),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF8F0),
                          borderRadius: BorderRadius.circular(
                            AppDimens.radiusSm,
                          ),
                          border: Border.all(
                            color: const Color(0xFFFDB022).withOpacity(0.3),
                          ),
                        ),
                        child: Text(
                          "Warning has been sent.",
                          style: TextStyle(
                            color: Color(0xFFB54708),
                            fontSize: AppDimens.fontSm,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    if (reportDetail.actionTaken == "dismissed")
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppDimens.sm),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFE4A4A).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(
                            AppDimens.radiusSm,
                          ),
                          border: Border.all(
                            color: const Color(0xFFFE4A4A).withOpacity(0.3),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Rejected",
                              style: TextStyle(
                                color: Color(0xFFB54708),
                                fontSize: AppDimens.fontSm,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text("Reason for rejection"),
                          ],
                        ),
                      ),
                    const SizedBox(height: AppDimens.md),
                    GridView.count(
                      shrinkWrap: true,
                      crossAxisCount: 2,
                      mainAxisSpacing: AppDimens.md,
                      crossAxisSpacing: AppDimens.md,
                      childAspectRatio: 3.5, // Adjusted to prevent overflow
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        _buildGridItem(
                          "Reporter",
                          "${reportDetail.reporter.firstName} ${reportDetail.reporter.lastName}",
                          role: reportDetail.reporter.role,
                        ),
                        _buildGridItem(
                          "Reported User",
                          "${reportDetail.subjectUser.firstName} ${reportDetail.subjectUser.firstName}",
                          role: reportDetail.subjectUser.role,
                        ),
                        _buildGridItem("Report ID", reportDetail.reportRef),
                        _buildGridItem(
                          "Status",
                          reportDetail.status,
                          isStatus: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppDimens.md),
                    _buildGridItem(
                      "Reason for Report",
                      reportDetail.reportKind,
                      isFullWidth: true,
                    ),
                    const SizedBox(height: AppDimens.md),
                    _buildGridItem(
                      "Description",
                      reportDetail.description,
                      isFullWidth: true,
                    ),

                    // const SizedBox(height: AppDimens.md),
                    // if (isSubjectUserNew)
                    //   Container(
                    //     padding: const EdgeInsets.all(AppDimens.sm),
                    //     decoration: BoxDecoration(
                    //       color: const Color(0xFFFEF8F0),
                    //       borderRadius: BorderRadius.circular(
                    //         AppDimens.radiusSm,
                    //       ),
                    //       border: Border.all(
                    //         color: const Color(0xFFFDB022).withOpacity(0.3),
                    //       ),
                    //     ),
                    //     child: Row(
                    //       children: [
                    //         const Icon(
                    //           Icons.info_outline,
                    //           color: Color(0xFFFDB022),
                    //           size: 20,
                    //         ),
                    //         const SizedBox(width: AppDimens.sm),
                    //         const Expanded(
                    //           child: Text(
                    //             "User cannot be suspended as the account is greater than 6 months old.",
                    //             style: TextStyle(
                    //               color: Color(0xFFB54708),
                    //               fontSize: AppDimens.fontSm,
                    //               fontWeight: FontWeight.w500,
                    //             ),
                    //           ),
                    //         ),
                    //       ],
                    //     ),
                    //   ),
                    if (reportDetail.status == "pending") ...[
                      const SizedBox(height: AppDimens.md),
                      Row(
                        spacing: AppDimens.md,
                        children: [
                          // ─── REJECT REPORT ───
                          Expanded(
                            child: PrimaryButton(
                              label: "Reject Report",
                              isOutlined: true,
                              textColor: AppColors.textPrimary,
                              borderSide: const BorderSide(
                                color: AppColors.textSecondary,
                              ),
                              onPressed: () async {
                                final parentContext =
                                    context; // Store dialog context
                                final confirmed = await showReportActionDialog(
                                  context,
                                  title: "Reject Report",
                                  inputLabel: "Reason for rejection",
                                  actionLabel: "Reject",
                                  actionColor: AppColors.error,
                                  onAction: (message) async {
                                    try {
                                      await ref
                                          .read(
                                            reportPageViewModelProvider
                                                .notifier,
                                          )
                                          .updateReport(
                                            widget.reportID,
                                            "dismissed",
                                            message,
                                          );
                                    } on DioException catch (e) {
                                      final errorMsg =
                                          e.response?.data['message'] ??
                                          "Something went wrong";
                                      if (parentContext.mounted) {
                                        ScaffoldMessenger.of(
                                          parentContext,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(errorMsg),
                                            backgroundColor: Colors.redAccent,
                                          ),
                                        );
                                      }
                                      rethrow; // Prevents dialog from returning 'true'
                                    } catch (e) {
                                      if (parentContext.mounted) {
                                        ScaffoldMessenger.of(
                                          parentContext,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(e.toString()),
                                            backgroundColor: Colors.redAccent,
                                          ),
                                        );
                                      }
                                      rethrow;
                                    }
                                  },
                                );

                                if (confirmed == true &&
                                    parentContext.mounted) {
                                  Navigator.of(parentContext).pop();
                                }
                              },
                            ),
                          ),

                          // ─── SEND WARNING ───
                          Expanded(
                            child: PrimaryButton(
                              label: "Send Warning",
                              onPressed: () async {
                                final parentContext = context;
                                final confirmed = await showReportActionDialog(
                                  context,
                                  title: "Send Warning",
                                  inputLabel: "Warning Message",
                                  actionLabel: "Send",
                                  onAction: (message) async {
                                    try {
                                      await ref
                                          .read(
                                            reportPageViewModelProvider
                                                .notifier,
                                          )
                                          .warnUser(widget.reportID, message);
                                    } on DioException catch (e) {
                                      final errorMsg =
                                          e.response?.data['message'] ??
                                          "Something went wrong";
                                      if (parentContext.mounted) {
                                        ScaffoldMessenger.of(
                                          parentContext,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(errorMsg),
                                            backgroundColor: Colors.redAccent,
                                          ),
                                        );
                                      }
                                      rethrow;
                                    } catch (e) {
                                      if (parentContext.mounted) {
                                        ScaffoldMessenger.of(
                                          parentContext,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(e.toString()),
                                            backgroundColor: Colors.redAccent,
                                          ),
                                        );
                                      }
                                      rethrow;
                                    }
                                  },
                                );

                                if (confirmed == true &&
                                    parentContext.mounted) {
                                  Navigator.of(parentContext).pop();
                                }
                              },
                            ),
                          ),

                          // ─── SUSPEND USER ───
                          Expanded(
                            child: PrimaryButton(
                              label: "Suspend User",
                              color: AppColors.error,
                              onPressed: () async {
                                final parentContext = context;
                                final confirmed = await showReportActionDialog(
                                  context,
                                  title: "Suspend User",
                                  inputLabel: "Reason for suspension",
                                  actionLabel: "Suspend",
                                  actionColor: AppColors.error,
                                  onAction: (message) async {
                                    try {
                                      await ref
                                          .read(
                                            reportPageViewModelProvider
                                                .notifier,
                                          )
                                          .suspendUser(
                                            widget.reportID,
                                            message,
                                          );
                                    } on DioException catch (e) {
                                      final errorMsg =
                                          e.response?.data['message'] ??
                                          "Something went wrong";
                                      if (parentContext.mounted) {
                                        ScaffoldMessenger.of(
                                          parentContext,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(errorMsg),
                                            backgroundColor: Colors.redAccent,
                                          ),
                                        );
                                      }
                                      rethrow;
                                    } catch (e) {
                                      if (parentContext.mounted) {
                                        ScaffoldMessenger.of(
                                          parentContext,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(e.toString()),
                                            backgroundColor: Colors.redAccent,
                                          ),
                                        );
                                      }
                                      rethrow;
                                    }
                                  },
                                );

                                if (confirmed == true &&
                                    parentContext.mounted) {
                                  Navigator.of(parentContext).pop();
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildGridItem(
    String label,
    String value, {
    bool isFullWidth = false,
    bool isRating = false,
    bool isStatus = false,
    String? role,
  }) {
    return Container(
      width: isFullWidth ? double.infinity : null,
      padding: const EdgeInsets.all(AppDimens.md),
      decoration: BoxDecoration(
        color: const Color(0xE8E8E8).withOpacity(0.38),
        borderRadius: BorderRadius.circular(AppDimens.radiusSm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w400,
              color: AppColors.textSecondary,
              fontSize: AppDimens.fontSm,
            ),
          ),
          isStatus
              ? Padding(
                  padding: const EdgeInsets.only(top: AppDimens.xs),
                  child: buildStatus(value),
                )
              : isRating
              ? Row(
                  children: [
                    const Icon(Icons.star, color: Color(0xFFFFB400), size: 16),
                    const SizedBox(width: 4),
                    Text(value),
                  ],
                )
              : Row(
                  spacing: AppDimens.md,
                  children: [
                    Text(
                      value,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: AppDimens.fontMd,
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                    if (role != null)
                      Text(
                        "[${role[0].toUpperCase()}${role.substring(1)}]",
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: AppDimens.fontMd,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                  ],
                ),
        ],
      ),
    );
  }
}
