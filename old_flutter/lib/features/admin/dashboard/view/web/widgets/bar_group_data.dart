import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class ReusableBarGroupData {
  final int x;
  final String groupLabel;
  final double primaryValue;
  final double secondaryValue;

  const ReusableBarGroupData({
    required this.x,
    required this.groupLabel,
    required this.primaryValue,
    required this.secondaryValue,
  });
}

class GenericGroupedBarChart extends StatelessWidget {
  final List<ReusableBarGroupData> groups;
  final String tooltipYearLabel;
  final String primaryLegendLabel;
  final String secondaryLegendLabel;
  final Color primaryBarColor;
  final Color secondaryBarColor;
  final double maxY;
  final double yInterval;
  final double barWidth;

  const GenericGroupedBarChart({
    super.key,
    required this.groups,
    this.tooltipYearLabel = "2026",
    this.primaryLegendLabel = "Completed",
    this.secondaryLegendLabel = "Active",
    this.primaryBarColor = const Color(0xFFCE60A8),
    this.secondaryBarColor = const Color(0xFF5AA2DC),
    this.maxY = 50000,
    this.yInterval = 10000,
    this.barWidth = 12,
  });

  @override
  Widget build(BuildContext context) {
    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxY,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (value) => FlLine(
            color: Colors.grey.withValues(alpha: 0.15),
            strokeWidth: 1,
          ),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              interval: yInterval,
              getTitlesWidget: (value, meta) {
                return Text(
                  '\$${(value / 1000).toStringAsFixed(0)}k',
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index >= 0 && index < groups.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      groups[index].groupLabel,
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (group) => Colors.white,
            tooltipBorder: const BorderSide(color: Color(0xFFE2E8F0), width: 1),
            tooltipPadding: const EdgeInsets.all(12),
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              final data = groups[groupIndex];
              return BarTooltipItem(
                '${data.groupLabel}, $tooltipYearLabel\n',
                const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                  fontSize: 14,
                ),
                children: [
                  TextSpan(
                    text:
                        '■ $primaryLegendLabel: ${data.primaryValue.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}\n',
                    style: TextStyle(
                      color: primaryBarColor,
                      fontSize: 12,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                  TextSpan(
                    text:
                        '■ $secondaryLegendLabel: ${data.secondaryValue.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}',
                    style: TextStyle(
                      color: secondaryBarColor,
                      fontSize: 12,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        barGroups: groups.map((g) {
          return BarChartGroupData(
            barsSpace: 4,
            x: g.x,
            barRods: [
              BarChartRodData(
                toY: g.primaryValue,
                color: primaryBarColor,
                width: barWidth,
                borderRadius: BorderRadius.zero,
              ),
              BarChartRodData(
                toY: g.secondaryValue,
                color: secondaryBarColor,
                width: barWidth,
                borderRadius: BorderRadius.zero,
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}
