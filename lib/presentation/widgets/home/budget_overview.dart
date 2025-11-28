import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/extensions.dart';
import '../../../domain/entities/budget.dart';
import '../common/app_card.dart';
import '../common/section_header.dart';

class BudgetOverview extends StatelessWidget {
  final List<Budget> budgets;
  final VoidCallback? onViewAll;

  const BudgetOverview({super.key, required this.budgets, this.onViewAll});

  @override
  Widget build(BuildContext context) {
    if (budgets.isEmpty) return const SizedBox.shrink();

    return Column(
      children: [
        SectionHeader(
          title: 'Ngân sách',
          actionText: 'Xem tất cả',
          onActionTap: onViewAll,
        ),
        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: budgets.take(3).length,
            itemBuilder: (context, index) {
              final budget = budgets[index];
              return _BudgetMiniCard(budget: budget);
            },
          ),
        ),
      ],
    );
  }
}

class _BudgetMiniCard extends StatelessWidget {
  final Budget budget;

  const _BudgetMiniCard({required this.budget});

  @override
  Widget build(BuildContext context) {
    final progress = budget.percentUsed / 100;
    final isOverBudget = budget.isOverBudget;
    final progressColor = isOverBudget
        ? AppColors.error
        : progress > 0.8
        ? AppColors.warning
        : AppColors.success;

    return Container(
      width: 160,
      margin: const EdgeInsets.only(right: 12),
      child: AppCard(
        margin: EdgeInsets.zero,
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              budget.name,
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  budget.spent.compactCurrency,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                Text(
                  '${budget.percentUsed.toStringAsFixed(0)}%',
                  style: TextStyle(
                    color: progressColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: progress.clamp(0.0, 1.0),
                backgroundColor: progressColor.withValues(alpha: 0.15),
                valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                minHeight: 4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
