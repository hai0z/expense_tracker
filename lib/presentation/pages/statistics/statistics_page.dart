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
import '../../blocs/wallet/wallet_bloc.dart';
import '../../widgets/common/app_card.dart';
import '../../widgets/common/category_icon.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../widgets/statistics/expense_chart.dart';
import '../../widgets/statistics/trend_chart.dart';

class StatisticsPage extends StatefulWidget {
  const StatisticsPage({super.key});

  @override
  State<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends State<StatisticsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _selectedPeriod = 1; // 0: Tuần, 1: Tháng, 2: Năm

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

  // Lấy khoảng thời gian dựa trên period đã chọn
  DateTimeRange _getDateRange() {
    final now = DateTime.now();
    switch (_selectedPeriod) {
      case 0: // Tuần
        final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
        return DateTimeRange(start: startOfWeek.startOfDay, end: now.endOfDay);
      case 1: // Tháng
        return DateTimeRange(start: now.startOfMonth, end: now.endOfMonth);
      case 2: // Năm
        return DateTimeRange(start: now.startOfYear, end: now.endOfYear);
      default:
        return DateTimeRange(start: now.startOfMonth, end: now.endOfMonth);
    }
  }

  // Lấy khoảng thời gian kỳ trước để so sánh
  DateTimeRange _getPreviousDateRange() {
    final now = DateTime.now();
    switch (_selectedPeriod) {
      case 0: // Tuần trước
        final startOfLastWeek = now.subtract(Duration(days: now.weekday + 6));
        final endOfLastWeek = startOfLastWeek.add(const Duration(days: 6));
        return DateTimeRange(
          start: startOfLastWeek.startOfDay,
          end: endOfLastWeek.endOfDay,
        );
      case 1: // Tháng trước
        final lastMonth = DateTime(now.year, now.month - 1, 1);
        return DateTimeRange(
          start: lastMonth.startOfMonth,
          end: lastMonth.endOfMonth,
        );
      case 2: // Năm trước
        final lastYear = DateTime(now.year - 1, 1, 1);
        return DateTimeRange(
          start: lastYear.startOfYear,
          end: lastYear.endOfYear,
        );
      default:
        final lastMonth = DateTime(now.year, now.month - 1, 1);
        return DateTimeRange(
          start: lastMonth.startOfMonth,
          end: lastMonth.endOfMonth,
        );
    }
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
              return BlocBuilder<WalletBloc, WalletState>(
                builder: (context, walletState) {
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
                              walletState,
                              TransactionType.expense,
                            ),
                            _buildStatisticsContent(
                              transactionState,
                              categoryState,
                              walletState,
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
    WalletState walletState,
    TransactionType type,
  ) {
    final dateRange = _getDateRange();
    final previousDateRange = _getPreviousDateRange();

    // Lọc transactions theo khoảng thời gian và loại
    final transactions = transactionState.transactions
        .where(
          (t) =>
              t.type == type &&
              t.date.isAfter(
                dateRange.start.subtract(const Duration(seconds: 1)),
              ) &&
              t.date.isBefore(dateRange.end.add(const Duration(seconds: 1))),
        )
        .toList();

    final previousTransactions = transactionState.transactions
        .where(
          (t) =>
              t.type == type &&
              t.date.isAfter(
                previousDateRange.start.subtract(const Duration(seconds: 1)),
              ) &&
              t.date.isBefore(
                previousDateRange.end.add(const Duration(seconds: 1)),
              ),
        )
        .toList();

    final total = transactions.fold(0.0, (sum, t) => sum + t.amount);
    final previousTotal = previousTransactions.fold(
      0.0,
      (sum, t) => sum + t.amount,
    );

    // Tính % thay đổi so với kỳ trước
    final changePercent = previousTotal > 0
        ? ((total - previousTotal) / previousTotal) * 100
        : (total > 0 ? 100.0 : 0.0);

    // Tính tổng theo category
    final Map<String, double> categoryTotals = {};
    for (final t in transactions) {
      categoryTotals[t.categoryId] =
          (categoryTotals[t.categoryId] ?? 0) + t.amount;
    }

    // Tính tổng theo ví
    final Map<String, double> walletTotals = {};
    for (final t in transactions) {
      walletTotals[t.walletId] = (walletTotals[t.walletId] ?? 0) + t.amount;
    }

    final categories = type == TransactionType.expense
        ? categoryState.expenseCategories
        : categoryState.incomeCategories;

    // Tính trung bình
    final avgPerDay = _calculateAveragePerDay(total, dateRange);

    // Dự báo cuối kỳ (chỉ cho tháng)
    final forecast = _calculateForecast(total, dateRange);

    // Dữ liệu cho trend chart
    final trendData = _buildTrendData(transactions, type);
    final trendAmounts = trendData['amounts']?.cast<double>() ?? <double>[];
    final trendLabels = trendData['labels']?.cast<String>() ?? <String>[];

    // Top giao dịch
    final topTransactions = [...transactions]
      ..sort((a, b) => b.amount.compareTo(a.amount));

    return RefreshIndicator(
      onRefresh: () async {
        context.read<TransactionBloc>().add(LoadTransactions());
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Tổng quan
            _buildOverviewCard(total, previousTotal, changePercent, type),
            const SizedBox(height: 16),

            // Thống kê nhanh
            _buildQuickStats(
              total,
              avgPerDay,
              transactions.length,
              forecast,
              type,
            ),
            const SizedBox(height: 24),

            // Biểu đồ xu hướng
            if (trendAmounts.isNotEmpty) ...[
              _buildSectionTitle(
                'Xu hướng ${_periods[_selectedPeriod].toLowerCase()}',
              ),
              const SizedBox(height: 12),
              AppCard(
                child: TrendChart(
                  incomeData: type == TransactionType.income
                      ? trendAmounts
                      : [],
                  expenseData: type == TransactionType.expense
                      ? trendAmounts
                      : [],
                  labels: trendLabels,
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Biểu đồ tròn theo danh mục
            if (categoryTotals.isNotEmpty) ...[
              _buildSectionTitle('Theo danh mục'),
              const SizedBox(height: 12),
              AppCard(
                child: ExpenseChart(
                  categoryTotals: categoryTotals,
                  categories: categories,
                  totalAmount: total,
                ),
              ),
              const SizedBox(height: 16),
              _buildCategoryList(categoryTotals, categories, total),
              const SizedBox(height: 24),
            ],

            // Thống kê theo ví
            if (walletTotals.isNotEmpty) ...[
              _buildSectionTitle('Theo ví'),
              const SizedBox(height: 12),
              _buildWalletStats(walletTotals, walletState, total),
              const SizedBox(height: 24),
            ],

            // Top giao dịch
            if (topTransactions.isNotEmpty) ...[
              _buildSectionTitle('Top giao dịch lớn nhất'),
              const SizedBox(height: 12),
              _buildTopTransactions(
                topTransactions.take(5).toList(),
                categoryState,
              ),
              const SizedBox(height: 24),
            ],

            // Không có dữ liệu
            if (categoryTotals.isEmpty)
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
                        'Chưa có dữ liệu trong ${_periods[_selectedPeriod].toLowerCase()} này',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(color: AppColors.textSecondary),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewCard(
    double total,
    double previousTotal,
    double changePercent,
    TransactionType type,
  ) {
    final isExpense = type == TransactionType.expense;
    final isIncrease = changePercent > 0;
    // Với chi tiêu: tăng = xấu (đỏ), giảm = tốt (xanh)
    // Với thu nhập: tăng = tốt (xanh), giảm = xấu (đỏ)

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
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isIncrease
                      ? Icons.trending_up_rounded
                      : Icons.trending_down_rounded,
                  color: Colors.white,
                  size: 16,
                ),
                const SizedBox(width: 4),
                Text(
                  '${isIncrease ? '+' : ''}${changePercent.toStringAsFixed(1)}% so với ${_getPreviousPeriodLabel()}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getPreviousPeriodLabel() {
    switch (_selectedPeriod) {
      case 0:
        return 'tuần trước';
      case 1:
        return 'tháng trước';
      case 2:
        return 'năm trước';
      default:
        return 'kỳ trước';
    }
  }

  Widget _buildQuickStats(
    double total,
    double avgPerDay,
    int transactionCount,
    double forecast,
    TransactionType type,
  ) {
    final isExpense = type == TransactionType.expense;
    final showForecast = _selectedPeriod == 1 && forecast > 0;

    return Column(
      children: [
        // Row 1: Trung bình và Số giao dịch
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'TB/ngày',
                avgPerDay.compactCurrency,
                Icons.calendar_today_rounded,
                AppColors.info,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Giao dịch',
                transactionCount.toString(),
                Icons.receipt_long_rounded,
                AppColors.warning,
              ),
            ),
          ],
        ),
        // Row 2: Dự báo (chỉ hiện khi xem theo tháng)
        if (showForecast) ...[
          const SizedBox(height: 12),
          _buildForecastCard(forecast, isExpense),
        ],
      ],
    );
  }

  Widget _buildForecastCard(double forecast, bool isExpense) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: (isExpense ? AppColors.error : AppColors.success)
                  .withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.auto_graph_rounded,
              color: isExpense ? AppColors.error : AppColors.success,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Dự báo cuối tháng',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  forecast.currencyFormat,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: isExpense ? AppColors.error : AppColors.success,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            isExpense ? Icons.trending_up_rounded : Icons.trending_up_rounded,
            color: isExpense ? AppColors.error : AppColors.success,
            size: 28,
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: Theme.of(
        context,
      ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
    );
  }

  double _calculateAveragePerDay(double total, DateTimeRange range) {
    final now = DateTime.now();
    final effectiveEnd = range.end.isBefore(now) ? range.end : now;
    final days = effectiveEnd.difference(range.start).inDays + 1;
    return days > 0 ? total / days : 0;
  }

  double _calculateForecast(double total, DateTimeRange range) {
    if (_selectedPeriod != 1) return 0; // Chỉ dự báo cho tháng

    final now = DateTime.now();
    final daysPassed = now.difference(range.start).inDays + 1;
    final totalDays = range.end.difference(range.start).inDays + 1;

    if (daysPassed <= 0) return 0;
    return (total / daysPassed) * totalDays;
  }

  Map<String, List<dynamic>> _buildTrendData(
    List<Transaction> transactions,
    TransactionType type,
  ) {
    if (transactions.isEmpty) return {};

    final Map<String, double> groupedData = {};
    final List<String> labels = [];

    switch (_selectedPeriod) {
      case 0: // Tuần - theo ngày
        final now = DateTime.now();
        final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
        for (int i = 0; i < 7; i++) {
          final day = startOfWeek.add(Duration(days: i));
          final key = day.dayMonth;
          labels.add(_getShortDayName(day.weekday));
          groupedData[key] = 0;
        }
        for (final t in transactions) {
          final key = t.date.dayMonth;
          if (groupedData.containsKey(key)) {
            groupedData[key] = groupedData[key]! + t.amount;
          }
        }
        break;

      case 1: // Tháng - theo tuần
        final now = DateTime.now();
        final startOfMonth = now.startOfMonth;
        int weekNum = 1;
        DateTime weekStart = startOfMonth;
        while (weekStart.isBefore(now.endOfMonth)) {
          final weekEnd = weekStart.add(const Duration(days: 6));
          labels.add('T$weekNum');
          final key = 'week_$weekNum';
          groupedData[key] = 0;

          for (final t in transactions) {
            if (t.date.isAfter(
                  weekStart.subtract(const Duration(seconds: 1)),
                ) &&
                t.date.isBefore(weekEnd.add(const Duration(days: 1)))) {
              groupedData[key] = groupedData[key]! + t.amount;
            }
          }

          weekStart = weekEnd.add(const Duration(days: 1));
          weekNum++;
        }
        break;

      case 2: // Năm - theo tháng
        for (int i = 1; i <= 12; i++) {
          labels.add('T$i');
          final key = 'month_$i';
          groupedData[key] = 0;
        }
        for (final t in transactions) {
          final key = 'month_${t.date.month}';
          if (groupedData.containsKey(key)) {
            groupedData[key] = groupedData[key]! + t.amount;
          }
        }
        break;
    }

    return {'amounts': groupedData.values.toList(), 'labels': labels};
  }

  String _getShortDayName(int weekday) {
    const days = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
    return days[weekday - 1];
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
            title: Text(category?.name ?? 'Điều chỉnh'),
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

  Widget _buildWalletStats(
    Map<String, double> walletTotals,
    WalletState walletState,
    double total,
  ) {
    final sortedEntries = walletTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: sortedEntries.map((entry) {
          final wallet = walletState.wallets.cast().firstWhere(
            (w) => w?.id == entry.key,
            orElse: () => null,
          );
          final percentage = total > 0 ? (entry.value / total) * 100 : 0.0;

          return ListTile(
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: (wallet?.color ?? AppColors.primary).withValues(
                  alpha: 0.15,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.account_balance_wallet_rounded,
                color: wallet?.color ?? AppColors.primary,
              ),
            ),
            title: Text(wallet?.name ?? 'Ví không xác định'),
            subtitle: Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: percentage / 100,
                      backgroundColor: (wallet?.color ?? AppColors.primary)
                          .withValues(alpha: 0.15),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        wallet?.color ?? AppColors.primary,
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

  Widget _buildTopTransactions(
    List<Transaction> transactions,
    CategoryState categoryState,
  ) {
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: transactions.asMap().entries.map((entry) {
          final index = entry.key;
          final transaction = entry.value;
          final category = categoryState.categories
              .cast<Category?>()
              .firstWhere(
                (c) => c?.id == transaction.categoryId,
                orElse: () => null,
              );

          return ListTile(
            leading: CircleAvatar(
              backgroundColor: _getRankColor(index),
              radius: 16,
              child: Text(
                '${index + 1}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
            title: Text(
              category?.name ?? 'Điều chỉnh',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            subtitle: Text(
              '${transaction.date.formatted}${transaction.note != null && transaction.note!.isNotEmpty ? ' • ${transaction.note}' : ''}',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: Text(
              transaction.amount.currencyFormat,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: transaction.type == TransactionType.expense
                    ? AppColors.error
                    : AppColors.success,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Color _getRankColor(int index) {
    switch (index) {
      case 0:
        return const Color(0xFFFFD700); // Gold
      case 1:
        return const Color(0xFFC0C0C0); // Silver
      case 2:
        return const Color(0xFFCD7F32); // Bronze
      default:
        return AppColors.textSecondary;
    }
  }
}
