import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../data/models/fuel_log_model.dart';

class MileageTrendChart extends StatelessWidget {
  final List<FuelLog> logs;

  const MileageTrendChart({super.key, required this.logs});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    // Sort logs by date
    final sortedLogs = List<FuelLog>.from(logs)..sort((a, b) => a.logDate.compareTo(b.logDate));
    
    // Take last 10 logs for better visibility
    final displayLogs = sortedLogs.length > 10 
        ? sortedLogs.sublist(sortedLogs.length - 10) 
        : sortedLogs;

    if (displayLogs.isEmpty) {
      return const Center(child: Text('No data available'));
    }

    final spots = displayLogs.asMap().entries.map((e) {
      return FlSpot(e.key.toDouble(), e.value.mileage);
    }).toList();

    final gradientColors = isDark 
        ? [AppColors.darkPrimaryStart, AppColors.darkPrimaryEnd]
        : [AppColors.lightPrimaryStart, AppColors.lightPrimaryEnd];

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (value) {
            return FlLine(
              color: theme.dividerColor.withAlpha(26),
              strokeWidth: 1,
            );
          },
        ),
        titlesData: FlTitlesData(
          show: true,
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) {
                return Text(
                  value.toInt().toString(),
                  style: theme.textTheme.labelSmall,
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        minX: 0,
        maxX: (displayLogs.length - 1).toDouble(),
        minY: 0,
        maxY: (displayLogs.map((e) => e.mileage).reduce((a, b) => a > b ? a : b) * 1.2),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            gradient: LinearGradient(colors: gradientColors),
            barWidth: 4,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                colors: gradientColors.map((color) => color.withAlpha(77)).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
