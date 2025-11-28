import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/extensions.dart';
import '../../../domain/entities/category.dart';
import '../../../domain/entities/transaction.dart';
import '../../blocs/category/category_bloc.dart';
import '../../blocs/transaction/transaction_bloc.dart';
import '../../widgets/common/app_card.dart';
import '../../widgets/common/category_icon.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../widgets/statistics/expense_chart.dart';

class StatisticsPage extends StatefulWidget {
  const StatisticsPage({super.key});

  @override
  State<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends State<StatisticsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _selectedPeriod = 1; // Mặc định là Tháng

  final List<String> _periods = ['Tuần', 'Tháng', 'Năm'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.statistics),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Chi tiêu'),
            Tab(text: 'Thu nhập'),
          ],
        ),
      ),
      body: BlocBuilder<TransactionBloc, TransactionState>(
        builder: (context, transactionState) {
          return BlocBuilder<CategoryBloc, CategoryState>(
            builder: (context, categoryState) {
              if (transactionState.status == TransactionStatus.loading) {
                return const LoadingIndicator();
              }

              return Column(
                children: [
                  _buildPeriodSelector(),
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildStatisticsContent(
                          transactionState,
                          categoryState,
                          TransactionType.expense,
                        ),
                        _buildStatisticsContent(
                          transactionState,
                          categoryState,
                          TransactionType.income,
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildPeriodSelector() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: _periods.asMap().entries.map((entry) {
          final isSelected = _selectedPeriod == entry.key;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedPeriod = entry.key),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  entry.value,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: isSelected ? Colors.white : AppColors.textSecondary,
                    fontWeight: isSelected
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildStatisticsContent(
    TransactionState transactionState,
    CategoryState categoryState,
    TransactionType type,
  ) {
    final transactions = transactionState.transactions
        .where((t) => t.type == type)
        .toList();
    final total = transactions.fold(0.0, (sum, t) => sum + t.amount);

    // Calculate totals by category
    final Map<String, double> categoryTotals = {};
    for (final t in transactions) {
      categoryTotals[t.categoryId] =
          (categoryTotals[t.categoryId] ?? 0) + t.amount;
    }

    final categories = type == TransactionType.expense
        ? categoryState.expenseCategories
        : categoryState.incomeCategories;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildTotalCard(total, type),
          const SizedBox(height: 24),
          if (categoryTotals.isNotEmpty) ...[
            AppCard(
              child: ExpenseChart(
                categoryTotals: categoryTotals,
                categories: categories,
                totalAmount: total,
              ),
            ),
            const SizedBox(height: 24),
            _buildCategoryList(categoryTotals, categories, total),
          ] else
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Icon(
                      Icons.pie_chart_outline_rounded,
                      size: 64,
                      color: AppColors.textLight,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Chưa có dữ liệu',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTotalCard(double total, TransactionType type) {
    final isExpense = type == TransactionType.expense;
    return AppCard(
      gradient: isExpense
          ? AppColors.expenseGradient
          : AppColors.incomeGradient,
      child: Column(
        children: [
          Text(
            isExpense ? 'Tổng chi tiêu' : 'Tổng thu nhập',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            total.currencyFormat,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryList(
    Map<String, double> categoryTotals,
    List<Category> categories,
    double total,
  ) {
    final sortedEntries = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: sortedEntries.map((entry) {
          final category = categories.cast<Category?>().firstWhere(
            (c) => c?.id == entry.key,
            orElse: () => null,
          );
          final percentage = (entry.value / total) * 100;

          // Lấy icon từ AppIcons dựa trên category.icon
          final iconData = category != null
              ? (AppIcons.categoryIcons[category.icon] ??
                    Icons.category_rounded)
              : Icons.category_rounded;

          return ListTile(
            leading: category != null
                ? CategoryIcon(category: category)
                : Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(iconData, color: AppColors.primary),
                  ),
            title: Text(category?.name ?? 'Khác'),
            subtitle: Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: percentage / 100,
                      backgroundColor: (category?.color ?? AppColors.primary)
                          .withValues(alpha: 0.15),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        category?.color ?? AppColors.primary,
                      ),
                      minHeight: 6,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${percentage.toStringAsFixed(1)}%',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            trailing: Text(
              entry.value.currencyFormat,
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
            ),
          );
        }).toList(),
      ),
    );
  }
}
