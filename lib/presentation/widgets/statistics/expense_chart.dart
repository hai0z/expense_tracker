import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../domain/entities/category.dart';

class ExpenseChart extends StatefulWidget {
  final Map<String, double> categoryTotals;
  final List<Category> categories;
  final double totalAmount;

  const ExpenseChart({
    super.key,
    required this.categoryTotals,
    required this.categories,
    required this.totalAmount,
  });

  @override
  State<ExpenseChart> createState() => _ExpenseChartState();
}

class _ExpenseChartState extends State<ExpenseChart> {
  int touchedIndex = -1;

  Category? _getCategoryById(String id) {
    try {
      return widget.categories.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.categoryTotals.isEmpty) {
      return const SizedBox.shrink();
    }

    final sortedEntries = widget.categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Column(
      children: [
        SizedBox(
          height: 200,
          child: PieChart(
            PieChartData(
              pieTouchData: PieTouchData(
                touchCallback: (FlTouchEvent event, pieTouchResponse) {
                  setState(() {
                    if (!event.isInterestedForInteractions ||
                        pieTouchResponse == null ||
                        pieTouchResponse.touchedSection == null) {
                      touchedIndex = -1;
                      return;
                    }
                    touchedIndex =
                        pieTouchResponse.touchedSection!.touchedSectionIndex;
                  });
                },
              ),
              borderData: FlBorderData(show: false),
              sectionsSpace: 2,
              centerSpaceRadius: 50,
              sections: _buildSections(sortedEntries),
            ),
          ),
        ),
        const SizedBox(height: 24),
        _buildLegend(sortedEntries),
      ],
    );
  }

  List<PieChartSectionData> _buildSections(
    List<MapEntry<String, double>> entries,
  ) {
    return entries.asMap().entries.map((entry) {
      final index = entry.key;
      final categoryId = entry.value.key;
      final amount = entry.value.value;
      final category = _getCategoryById(categoryId);
      final isTouched = index == touchedIndex;
      final percentage = (amount / widget.totalAmount) * 100;

      return PieChartSectionData(
        color:
            category?.color ??
            AppColors.categoryColors[index % AppColors.categoryColors.length],
        value: amount,
        title: isTouched ? '${percentage.toStringAsFixed(1)}%' : '',
        radius: isTouched ? 60 : 50,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList();
  }

  Widget _buildLegend(List<MapEntry<String, double>> entries) {
    return Wrap(
      spacing: 16,
      runSpacing: 12,
      children: entries.take(6).map((entry) {
        final category = _getCategoryById(entry.key);
        final percentage = (entry.value / widget.totalAmount) * 100;

        return SizedBox(
          width: MediaQuery.of(context).size.width / 2 - 32,
          child: Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: category?.color ?? AppColors.primary,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  category?.name ?? 'Khác',
                  style: Theme.of(context).textTheme.bodySmall,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                '${percentage.toStringAsFixed(1)}%',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
