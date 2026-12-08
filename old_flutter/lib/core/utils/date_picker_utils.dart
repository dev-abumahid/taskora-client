import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

/// Opens a web-friendly, horizontal-month DateRangePicker dialog.
Future<DateTimeRange?> showWebDateRangePicker({
  required BuildContext context,
  DateTimeRange? initialDateRange,
  DateTime? firstDate,
  DateTime? lastDate,
}) async {
  return showDialog<DateTimeRange>(
    context: context,
    builder: (ctx) => _WebDateRangeDialog(
      initialRange: initialDateRange,
      firstDate: firstDate ?? DateTime(2024, 1, 1),
      lastDate: lastDate ?? DateTime.now().add(const Duration(days: 365)),
    ),
  );
}

class _WebDateRangeDialog extends StatefulWidget {
  final DateTimeRange? initialRange;
  final DateTime firstDate;
  final DateTime lastDate;

  const _WebDateRangeDialog({
    this.initialRange,
    required this.firstDate,
    required this.lastDate,
  });

  @override
  State<_WebDateRangeDialog> createState() => _WebDateRangeDialogState();
}

class _WebDateRangeDialogState extends State<_WebDateRangeDialog> {
  late DateTime _displayedMonth;
  DateTime? _startDate;
  DateTime? _endDate;

  final DateFormat _monthFormat = DateFormat('MMMM yyyy');
  final DateFormat _rangeDisplayFormat = DateFormat('dd MMM yyyy');

  @override
  void initState() {
    super.initState();
    if (widget.initialRange != null) {
      _startDate = DateTime(
        widget.initialRange!.start.year,
        widget.initialRange!.start.month,
        widget.initialRange!.start.day,
      );
      _endDate = DateTime(
        widget.initialRange!.end.year,
        widget.initialRange!.end.month,
        widget.initialRange!.end.day,
      );
      _displayedMonth = DateTime(_endDate!.year, _endDate!.month, 1);
    } else {
      _startDate = null;
      _endDate = null;
      final now = DateTime.now();
      _displayedMonth = DateTime(now.year, now.month, 1);
    }
  }

  void _prevMonth() {
    setState(() {
      _displayedMonth = DateTime(
        _displayedMonth.year,
        _displayedMonth.month - 1,
        1,
      );
    });
  }

  void _nextMonth() {
    setState(() {
      _displayedMonth = DateTime(
        _displayedMonth.year,
        _displayedMonth.month + 1,
        1,
      );
    });
  }

  void _onDaySelected(DateTime day) {
    setState(() {
      if (_startDate == null || _endDate != null) {
        // Reset and start new range
        _startDate = day;
        _endDate = null;
      } else {
        // Complete the range
        if (day.isBefore(_startDate!)) {
          _startDate = day;
        } else {
          _endDate = day;
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isNarrow = screenWidth < 460;

    final daysInMonth =
        DateTime(_displayedMonth.year, _displayedMonth.month + 1, 0).day;
    final firstWeekday =
        DateTime(_displayedMonth.year, _displayedMonth.month, 1).weekday % 7; // 0 = Sunday

    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: isNarrow ? screenWidth * 0.95 : 380),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Header: Title & Close ─────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Select Date Range',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF111827),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 20),
                    color: const Color(0xFF6B7280),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(color: Color(0xFFF1F5F9), height: 1),
              const SizedBox(height: 10),

              // ── Horizontal Month Navigation Header ───────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left_rounded, size: 22),
                    color: const Color(0xFF374151),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    tooltip: 'Previous month',
                    onPressed: _prevMonth,
                  ),
                  Text(
                    _monthFormat.format(_displayedMonth),
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF111827),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right_rounded, size: 22),
                    color: const Color(0xFF374151),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    tooltip: 'Next month',
                    onPressed: _nextMonth,
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // ── Days of Week Header ─────────────────────────────────────
              Row(
                children: const [
                  _WeekdayLabel('Su'),
                  _WeekdayLabel('Mo'),
                  _WeekdayLabel('Tu'),
                  _WeekdayLabel('We'),
                  _WeekdayLabel('Th'),
                  _WeekdayLabel('Fr'),
                  _WeekdayLabel('Sa'),
                ],
              ),
              const SizedBox(height: 6),

              // ── Calendar Grid ───────────────────────────────────────────
              _buildMonthGrid(daysInMonth, firstWeekday),
              const SizedBox(height: 14),

              // ── Selected Summary Bar ────────────────────────────────────
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today_rounded,
                        size: 14, color: AppColors.primaryNew),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _startDate == null
                            ? 'Select start date'
                            : _endDate != null
                                ? '${_rangeDisplayFormat.format(_startDate!)} — ${_rangeDisplayFormat.format(_endDate!)}'
                                : '${_rangeDisplayFormat.format(_startDate!)} — (Select end date)',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: _startDate == null
                              ? const Color(0xFF94A3B8)
                              : const Color(0xFF1E293B),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // ── Action Buttons ──────────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF64748B),
                    ),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 8),
                  PrimaryButton(
                    label: 'Apply Range',
                    onPressed: _startDate == null
                        ? null
                        : () {
                            final effectiveEnd = _endDate ?? _startDate!;
                            Navigator.of(context).pop(
                              DateTimeRange(start: _startDate!, end: effectiveEnd),
                            );
                          },
                    color: AppColors.primaryNew,
                    height: 36,
                    width: null,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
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

  Widget _buildMonthGrid(int daysInMonth, int firstWeekday) {
    final totalCells = firstWeekday + daysInMonth;
    final rowCount = (totalCells / 7).ceil();

    return Column(
      children: List.generate(rowCount, (rowIndex) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            children: List.generate(7, (colIndex) {
              final cellIndex = rowIndex * 7 + colIndex;
              final dayNumber = cellIndex - firstWeekday + 1;

              if (dayNumber < 1 || dayNumber > daysInMonth) {
                return const Expanded(child: SizedBox(height: 32));
              }

              final cellDate = DateTime(
                _displayedMonth.year,
                _displayedMonth.month,
                dayNumber,
              );

              final isStart = _startDate != null &&
                  cellDate.year == _startDate!.year &&
                  cellDate.month == _startDate!.month &&
                  cellDate.day == _startDate!.day;

              final isEnd = _endDate != null &&
                  cellDate.year == _endDate!.year &&
                  cellDate.month == _endDate!.month &&
                  cellDate.day == _endDate!.day;

              final isInRange = _startDate != null &&
                  _endDate != null &&
                  cellDate.isAfter(_startDate!) &&
                  cellDate.isBefore(_endDate!);

              return Expanded(
                child: _buildDayCell(
                  dayNumber: dayNumber,
                  cellDate: cellDate,
                  isStart: isStart,
                  isEnd: isEnd,
                  isInRange: isInRange,
                ),
              );
            }),
          ),
        );
      }),
    );
  }

  Widget _buildDayCell({
    required int dayNumber,
    required DateTime cellDate,
    required bool isStart,
    required bool isEnd,
    required bool isInRange,
  }) {
    final isEdge = isStart || isEnd;
    final hasCompleteRange = _endDate != null;

    Color? rangeBandColor;
    if (isInRange) {
      rangeBandColor = AppColors.primaryNew.withValues(alpha: 0.12);
    }

    return InkWell(
      onTap: () => _onDaySelected(cellDate),
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: 32,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Range connecting strip behind
            if (hasCompleteRange) ...[
              if (isInRange)
                Positioned.fill(
                  child: Container(color: rangeBandColor),
                ),
              if (isStart && _endDate != null && _startDate != null && !_endDate!.isAtSameMomentAs(_startDate!))
                Positioned(
                  left: 16,
                  right: 0,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    color: AppColors.primaryNew.withValues(alpha: 0.12),
                  ),
                ),
              if (isEnd && _startDate != null && !_startDate!.isAtSameMomentAs(_endDate!))
                Positioned(
                  left: 0,
                  right: 16,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    color: AppColors.primaryNew.withValues(alpha: 0.12),
                  ),
                ),
            ],

            // Day circle
            Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isEdge ? AppColors.primaryNew : Colors.transparent,
              ),
              child: Text(
                '$dayNumber',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isEdge ? FontWeight.bold : (isInRange ? FontWeight.w600 : FontWeight.w400),
                  color: isEdge
                      ? Colors.white
                      : (isInRange
                          ? AppColors.primaryNew
                          : const Color(0xFF1E293B)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeekdayLabel extends StatelessWidget {
  final String label;
  const _WeekdayLabel(this.label);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Center(
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: Color(0xFF94A3B8),
          ),
        ),
      ),
    );
  }
}
