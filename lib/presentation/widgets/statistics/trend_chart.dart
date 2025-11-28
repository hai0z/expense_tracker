import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/extensions.dart';

class TrendChart extends StatefulWidget {
  final List<double> incomeData;
  final List<double> expenseData;
  final List<String> labels;

  const TrendChart({
    super.key,
    required this.incomeData,
    required this.expenseData,
    required this.labels,
  });

  @override
  State<TrendChart> createState() => _TrendChartState();
}

class _TrendChartState extends State<TrendChart> {
  List<int> touchedIndices = [];

  @override
  Widget build(BuildContext context) {
    final hasIncome = widget.incomeData.isNotEmpty;
    final hasExpense = widget.expenseData.isNotEmpty;

    if (!hasIncome && !hasExpense) {
      return const SizedBox.shrink();
    }

    final data = hasIncome ? widget.incomeData : widget.expenseData;
    final color = hasIncome ? AppColors.success : AppColors.error;
    final maxY = data.isEmpty
        ? 100.0
        : data.reduce((a, b) => a > b ? a : b) * 1.3;
    final minY = 0.0;

    return Column(
      children: [
        SizedBox(
          height: 220,
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              maxY: maxY,
              minY: minY,
              barTouchData: BarTouchData(
                enabled: true,
                touchTooltipData: BarTouchTooltipData(
                  tooltipPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  tooltipMargin: 8,
                  getTooltipItem: (group, groupIndex, rod, rodIndex) {
                    return BarTooltipItem(
                      '${widget.labels[groupIndex]}\n',
                      TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w500,
                        fontSize: 12,
                      ),
                      children: [
                        TextSpan(
                          text: rod.toY.currencyFormat,
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    );
                  },
                ),
                touchCallback: (FlTouchEvent event, barTouchResponse) {
                  setState(() {
                    if (!event.isInterestedForInteractions ||
                        barTouchResponse == null ||
                        barTouchResponse.spot == null) {
                      touchedIndices = [];
                      return;
                    }
                    touchedIndices = [
                      barTouchResponse.spot!.touchedBarGroupIndex,
                    ];
                  });
                },
              ),
              titlesData: FlTitlesData(
                show: true,
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 30,
                    getTitlesWidget: (value, meta) {
                      final index = value.toInt();
                      if (index >= 0 && index < widget.labels.length) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            widget.labels[index],
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                              fontWeight: touchedIndices.contains(index)
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: maxY / 4,
                    reservedSize: 50,
                    getTitlesWidget: (value, meta) {
                      if (value == minY) return const SizedBox.shrink();
                      return Text(
                        value.compactCurrency,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 10,
                        ),
                      );
                    },
                  ),
                ),
              ),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: maxY / 4,
                getDrawingHorizontalLine: (value) {
                  return FlLine(
                    color: AppColors.textLight.withValues(alpha: 0.2),
                    strokeWidth: 1,
                  );
                },
              ),
              borderData: FlBorderData(show: false),
              barGroups: _buildBarGroups(data, color),
            ),
          ),
        ),
        const SizedBox(height: 16),
        _buildSummary(data, color, hasIncome),
      ],
    );
  }

  List<BarChartGroupData> _buildBarGroups(List<double> data, Color color) {
    return data.asMap().entries.map((entry) {
      final index = entry.key;
      final value = entry.value;
      final isTouched = touchedIndices.contains(index);

      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: value,
            color: isTouched ? color : color.withValues(alpha: 0.7),
            width: 20,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
            backDrawRodData: BackgroundBarChartRodData(
              show: true,
              color: color.withValues(alpha: 0.1),
            ),
          ),
        ],
      );
    }).toList();
  }

  Widget _buildSummary(List<double> data, Color color, bool isIncome) {
    if (data.isEmpty) return const SizedBox.shrink();

    final total = data.fold(0.0, (sum, v) => sum + v);
    final avg = total / data.length;
    final max = data.reduce((a, b) => a > b ? a : b);
    final maxIndex = data.indexOf(max);

    return Row(
      children: [
        Expanded(
          child: _buildSummaryItem(
            'Cao nhất',
            max.compactCurrency,
            widget.labels.isNotEmpty && maxIndex < widget.labels.length
                ? widget.labels[maxIndex]
                : '',
            color,
          ),
        ),
        Container(
          width: 1,
          height: 40,
          color: AppColors.textLight.withValues(alpha: 0.3),
        ),
        Expanded(
          child: _buildSummaryItem(
            'Trung bình',
            avg.compactCurrency,
            '',
            AppColors.info,
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryItem(
    String label,
    String value,
    String sublabel,
    Color color,
  ) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        if (sublabel.isNotEmpty)
          Text(
            sublabel,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
          ),
      ],
    );
  }
}
