import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/core/utils/date_picker_utils.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/data/admin_referral_api_service.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/model/referral_report_response_model.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/dialog/dialog_header.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

import 'package:service_marketplace_au_frontend/core/utils/file_downloader_stub.dart'
    if (dart.library.js_interop) 'package:service_marketplace_au_frontend/core/utils/file_downloader_web.dart';

Future<void> showExportReferralReportDialog({
  required BuildContext context,
  required DateTime fromDate,
  required DateTime toDate,
  String? initialProgram,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => ExportReferralReportDialog(
      initialFrom: fromDate,
      initialTo: toDate,
      initialProgram: initialProgram,
    ),
  );
}

class ExportReferralReportDialog extends ConsumerStatefulWidget {
  final DateTime initialFrom;
  final DateTime initialTo;
  final String? initialProgram;

  const ExportReferralReportDialog({
    super.key,
    required this.initialFrom,
    required this.initialTo,
    this.initialProgram,
  });

  @override
  ConsumerState<ExportReferralReportDialog> createState() =>
      _ExportReferralReportDialogState();
}

class _ExportReferralReportDialogState
    extends ConsumerState<ExportReferralReportDialog> {
  late DateTime _fromDate;
  late DateTime _toDate;
  String _selectedProgram = ''; // '' = Both, 'provider', 'seeker'
  int _selectedPresetIndex = 0; // 0: 7D, 1: 30D, 2: Custom
  bool _isDownloading = false;
  String? _errorMessage;

  final DateFormat _dateFormat = DateFormat('yyyy-MM-dd');
  final DateFormat _displayDateFormat = DateFormat('dd MMM yyyy');

  @override
  void initState() {
    super.initState();
    _fromDate = widget.initialFrom;
    _toDate = widget.initialTo;
    _selectedProgram = widget.initialProgram ?? '';
  }

  void _applyPreset(int days, int index) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    setState(() {
      _selectedPresetIndex = index;
      _toDate = today;
      _fromDate = today.subtract(Duration(days: days - 1));
    });
  }

  Future<void> _pickDateRange() async {
    final picked = await showWebDateRangePicker(
      context: context,
      initialDateRange: DateTimeRange(start: _fromDate, end: _toDate),
    );

    if (picked != null) {
      setState(() {
        _selectedPresetIndex = 2; // Custom
        _fromDate = picked.start;
        _toDate = picked.end;
      });
    }
  }

  Future<void> _handleDownload() async {
    setState(() {
      _isDownloading = true;
      _errorMessage = null;
    });

    try {
      final api = ref.read(adminReferralApiServiceProvider);
      final fromStr = _dateFormat.format(_fromDate);
      final toStr = _dateFormat.format(_toDate);

      final ReferralReportResponseModel report = await api.getReferralReport(
        program: _selectedProgram.isEmpty ? null : _selectedProgram,
        from: fromStr,
        to: toStr,
        format: 'csv',
      );

      if (report.contentBase64.isNotEmpty) {
        final bytes = base64Decode(report.contentBase64);
        downloadFileBytes(bytes, report.filename, mimeType: report.mimeType);

        if (mounted) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.check_circle_rounded,
                      color: Colors.white, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Report "${report.filename}" downloaded successfully (${report.rowCount} rows).',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
              backgroundColor: const Color(0xFF059669),
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 4),
            ),
          );
        }
      } else {
        setState(() {
          _errorMessage = 'Report generated but received empty content.';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() => _isDownloading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = LayoutUtils.isMobile(context);

    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 40,
        vertical: 24,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              const DialogHeader(
                title: 'Export Referral Report',
                showClose: true,
                showTitle: true,
                showDivider: true,
              ),
              const SizedBox(height: 12),

              // 1. Program Selection
              const Text(
                'Target Program',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF374151),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildProgramCard(
                      title: 'Both Programs',
                      subtitle: 'Combined report',
                      icon: Icons.all_inclusive_rounded,
                      value: '',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildProgramCard(
                      title: 'Provider',
                      subtitle: 'Cash rewards',
                      icon: Icons.engineering_outlined,
                      value: 'provider',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildProgramCard(
                      title: 'Seeker',
                      subtitle: 'Cashback credits',
                      icon: Icons.person_search_outlined,
                      value: 'seeker',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // 2. Date Range
              const Text(
                'Date Range',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF374151),
                ),
              ),
              const SizedBox(height: 8),

              // Quick Presets
              Row(
                children: [
                  _buildPresetChip('Last 7 Days', 0, 7),
                  const SizedBox(width: 8),
                  _buildPresetChip('Last 30 Days', 1, 30),
                ],
              ),
              const SizedBox(height: 10),

              // Date display container with Change button
              InkWell(
                onTap: _pickDateRange,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_month_rounded,
                        size: 18,
                        color: AppColors.primaryNew,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '${_displayDateFormat.format(_fromDate)} — ${_displayDateFormat.format(_toDate)}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF111827),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFFE5E7EB)),
                        ),
                        child: const Text(
                          'Change',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primaryNew,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Error display
              if (_errorMessage != null) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF2F2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFFCA5A5)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline_rounded,
                          size: 16, color: AppColors.error),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFFB91C1C),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 22),

              // Actions
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _isDownloading
                        ? null
                        : () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      foregroundColor: const Color(0xFF6B7280),
                    ),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 10),
                  PrimaryButton(
                    label: _isDownloading ? 'Generating...' : 'Download CSV',
                    prefixIcon:
                        _isDownloading ? null : Icons.download_rounded,
                    isLoading: _isDownloading,
                    onPressed: _handleDownload,
                    color: AppColors.primaryNew,
                    height: 40,
                    width: null,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPresetChip(String label, int index, int? days) {
    final isSelected = _selectedPresetIndex == index;

    return InkWell(
      onTap: () {
        if (days != null) {
          _applyPreset(days, index);
        } else {
          _pickDateRange();
        }
      },
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryNew
              : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected ? Colors.white : const Color(0xFF475569),
          ),
        ),
      ),
    );
  }

  Widget _buildProgramCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required String value,
  }) {
    final isSelected = _selectedProgram == value;

    return InkWell(
      onTap: () => setState(() => _selectedProgram = value),
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryNew.withValues(alpha: 0.04)
              : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected
                ? AppColors.primaryNew
                : const Color(0xFFE5E7EB),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: isSelected
                      ? AppColors.primaryNew
                      : const Color(0xFF6B7280),
                ),
                const Spacer(),
                Icon(
                  isSelected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  size: 15,
                  color: isSelected
                      ? AppColors.primaryNew
                      : const Color(0xFFD1D5DB),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isSelected
                    ? AppColors.primaryNew
                    : const Color(0xFF111827),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 10.5,
                color: Color(0xFF6B7280),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
