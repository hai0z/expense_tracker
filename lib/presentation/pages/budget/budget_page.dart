import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/extensions.dart';
import '../../../domain/entities/budget.dart';
import '../../../domain/entities/category.dart';
import '../../blocs/budget/budget_bloc.dart';
import '../../blocs/category/category_bloc.dart';
import '../../widgets/budget/budget_card.dart';
import '../../widgets/common/category_icon.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/loading_indicator.dart';

class BudgetPage extends StatefulWidget {
  const BudgetPage({super.key});

  @override
  State<BudgetPage> createState() => _BudgetPageState();
}

class _BudgetPageState extends State<BudgetPage> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    context.read<BudgetBloc>().add(LoadBudgets());
    context.read<CategoryBloc>().add(LoadCategories());
  }

  void _showAddBudgetDialog() {
    final nameController = TextEditingController();
    final amountController = TextEditingController();
    BudgetPeriod selectedPeriod = BudgetPeriod.monthly;
    Category? selectedCategory;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          final categoryState = context.watch<CategoryBloc>().state;
          final expenseCategories = categoryState.expenseCategories;

          return Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 16,
              bottom: MediaQuery.of(context).viewInsets.bottom + 16,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tạo ngân sách mới',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Tên ngân sách',
                      hintText: 'VD: Chi tiêu hàng tháng',
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Hạn mức',
                      hintText: '0',
                      suffixText: '₫',
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Chu kỳ',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: BudgetPeriod.values
                        .where((p) => p != BudgetPeriod.custom)
                        .map((period) {
                          final isSelected = selectedPeriod == period;
                          return ChoiceChip(
                            label: Text(_getPeriodLabel(period)),
                            selected: isSelected,
                            onSelected: (selected) {
                              setModalState(() => selectedPeriod = period);
                            },
                          );
                        })
                        .toList(),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Danh mục (tùy chọn)',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Để trống nếu muốn áp dụng cho tất cả chi tiêu',
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: AppColors.textLight),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('Tất cả'),
                        selected: selectedCategory == null,
                        onSelected: (selected) {
                          setModalState(() => selectedCategory = null);
                        },
                      ),
                      ...expenseCategories.map((category) {
                        final isSelected = selectedCategory?.id == category.id;
                        return ChoiceChip(
                          avatar: CategoryIcon(
                            category: category,
                            size: 24,
                            showBackground: false,
                          ),
                          label: Text(category.name),
                          selected: isSelected,
                          onSelected: (selected) {
                            setModalState(() => selectedCategory = category);
                          },
                        );
                      }),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        if (nameController.text.isEmpty ||
                            amountController.text.isEmpty) {
                          return;
                        }

                        final now = DateTime.now();
                        DateTime startDate;
                        DateTime endDate;

                        switch (selectedPeriod) {
                          case BudgetPeriod.daily:
                            startDate = DateTime(now.year, now.month, now.day);
                            endDate = DateTime(
                              now.year,
                              now.month,
                              now.day,
                              23,
                              59,
                              59,
                            );
                            break;
                          case BudgetPeriod.weekly:
                            startDate = now.subtract(
                              Duration(days: now.weekday - 1),
                            );
                            startDate = DateTime(
                              startDate.year,
                              startDate.month,
                              startDate.day,
                            );
                            endDate = startDate.add(
                              const Duration(
                                days: 6,
                                hours: 23,
                                minutes: 59,
                                seconds: 59,
                              ),
                            );
                            break;
                          case BudgetPeriod.monthly:
                            startDate = DateTime(now.year, now.month, 1);
                            endDate = DateTime(
                              now.year,
                              now.month + 1,
                              0,
                              23,
                              59,
                              59,
                            );
                            break;
                          case BudgetPeriod.yearly:
                            startDate = DateTime(now.year, 1, 1);
                            endDate = DateTime(now.year, 12, 31, 23, 59, 59);
                            break;
                          case BudgetPeriod.custom:
                            startDate = now;
                            endDate = now.add(const Duration(days: 30));
                            break;
                        }

                        final budget = Budget(
                          id: const Uuid().v4(),
                          name: nameController.text,
                          amount: double.parse(
                            amountController.text.replaceAll(',', ''),
                          ),
                          categoryId: selectedCategory?.id,
                          period: selectedPeriod,
                          startDate: startDate,
                          endDate: endDate,
                          createdAt: now,
                          updatedAt: now,
                        );

                        context.read<BudgetBloc>().add(AddBudget(budget));
                        Navigator.pop(context);
                      },
                      child: const Text('Tạo ngân sách'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showDeleteConfirmation(Budget budget) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa ngân sách?'),
        content: Text('Bạn có chắc muốn xóa ngân sách "${budget.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () {
              context.read<BudgetBloc>().add(DeleteBudget(budget.id));
              Navigator.pop(context);
            },
            child: const Text('Xóa', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }

  String _getPeriodLabel(BudgetPeriod period) {
    switch (period) {
      case BudgetPeriod.daily:
        return 'Ngày';
      case BudgetPeriod.weekly:
        return 'Tuần';
      case BudgetPeriod.monthly:
        return 'Tháng';
      case BudgetPeriod.yearly:
        return 'Năm';
      case BudgetPeriod.custom:
        return 'Tùy chỉnh';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.budgets),
        actions: [
          IconButton(
            onPressed: _showAddBudgetDialog,
            icon: const Icon(Icons.add_rounded),
            tooltip: 'Tạo ngân sách',
          ),
        ],
      ),
      body: BlocBuilder<BudgetBloc, BudgetState>(
        builder: (context, budgetState) {
          return BlocBuilder<CategoryBloc, CategoryState>(
            builder: (context, categoryState) {
              if (budgetState.status == BudgetStatus.loading) {
                return const LoadingIndicator();
              }

              if (budgetState.budgets.isEmpty) {
                return EmptyState(
                  icon: AppIcons.budgets,
                  title: 'Chưa có ngân sách',
                  subtitle: 'Tạo ngân sách để kiểm soát chi tiêu',
                  action: ElevatedButton.icon(
                    onPressed: _showAddBudgetDialog,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Tạo ngân sách'),
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () async => _loadData(),
                child: ListView(
                  padding: const EdgeInsets.only(top: 8, bottom: 100),
                  children: [
                    // Summary card
                    _buildSummaryCard(budgetState.budgets),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'Danh sách ngân sách',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...budgetState.budgets.map((budget) {
                      final category = budget.categoryId != null
                          ? categoryState.categories
                                .cast<Category?>()
                                .firstWhere(
                                  (c) => c?.id == budget.categoryId,
                                  orElse: () => null,
                                )
                          : null;

                      return Dismissible(
                        key: Key(budget.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          color: AppColors.error,
                          child: const Icon(
                            Icons.delete_rounded,
                            color: Colors.white,
                          ),
                        ),
                        confirmDismiss: (_) async {
                          _showDeleteConfirmation(budget);
                          return false;
                        },
                        child: BudgetCard(
                          budget: budget,
                          category: category,
                          onTap: () => _showBudgetDetail(budget, category),
                        ),
                      );
                    }),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildSummaryCard(List<Budget> budgets) {
    final totalBudget = budgets.fold(0.0, (sum, b) => sum + b.amount);
    final totalSpent = budgets.fold(0.0, (sum, b) => sum + b.spent);
    final overBudgetCount = budgets.where((b) => b.isOverBudget).length;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildSummaryItem('Tổng ngân sách', totalBudget.currencyFormat),
              _buildSummaryItem('Đã chi', totalSpent.currencyFormat),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildSummaryItem(
                'Còn lại',
                (totalBudget - totalSpent).currencyFormat,
              ),
              if (overBudgetCount > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.warning_rounded,
                        color: Colors.white,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$overBudgetCount vượt ngân sách',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.8),
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  void _showBudgetDetail(Budget budget, Category? category) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (category != null)
                  CategoryIcon(category: category, size: 48)
                else
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.account_balance_wallet_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        budget.name,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(
                        category?.name ?? 'Tất cả danh mục',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildDetailRow('Hạn mức', budget.amount.currencyFormat),
            _buildDetailRow('Đã chi', budget.spent.currencyFormat),
            _buildDetailRow(
              'Còn lại',
              budget.remaining.currencyFormat,
              valueColor: budget.isOverBudget
                  ? AppColors.error
                  : AppColors.success,
            ),
            _buildDetailRow('Chu kỳ', budget.periodLabel),
            _buildDetailRow(
              'Thời gian',
              '${budget.startDate.formatted} - ${budget.endDate.formatted}',
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: (budget.percentUsed / 100).clamp(0.0, 1.0),
                backgroundColor: AppColors.textLight.withValues(alpha: 0.2),
                valueColor: AlwaysStoppedAnimation<Color>(
                  budget.isOverBudget ? AppColors.error : AppColors.success,
                ),
                minHeight: 12,
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                '${budget.percentUsed.toStringAsFixed(1)}% đã sử dụng',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _showDeleteConfirmation(budget);
                    },
                    icon: const Icon(
                      Icons.delete_rounded,
                      color: AppColors.error,
                    ),
                    label: const Text(
                      'Xóa',
                      style: TextStyle(color: AppColors.error),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}
