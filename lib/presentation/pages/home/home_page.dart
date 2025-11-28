import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/extensions.dart';
import '../../../domain/entities/transaction.dart';
import '../../../domain/entities/category.dart';
import '../../blocs/budget/budget_bloc.dart';
import '../../blocs/category/category_bloc.dart';
import '../../blocs/transaction/transaction_bloc.dart';
import '../../blocs/wallet/wallet_bloc.dart';
import '../../blocs/recurring/recurring_bloc.dart';
import '../../blocs/savings/savings_bloc.dart';
import '../../widgets/common/app_card.dart';
import '../../widgets/common/category_icon.dart';
import '../../widgets/home/balance_card.dart';
import '../../widgets/home/quick_actions.dart';
import '../../widgets/home/recent_transactions.dart';
import '../../widgets/common/loading_indicator.dart';
import '../transaction/add_transaction_page.dart';
import '../transaction/transactions_page.dart';
import '../wallet/wallet_page.dart';
import '../recurring/recurring_page.dart';
import '../savings/savings_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    context.read<TransactionBloc>().add(LoadTransactions());
    context.read<WalletBloc>().add(LoadWallets());
    context.read<CategoryBloc>().add(LoadCategories());
    context.read<BudgetBloc>().add(LoadBudgets());
    context.read<RecurringBloc>().add(LoadRecurringTransactions());
    context.read<SavingsBloc>().add(LoadSavingsGoals());
  }

  void _navigateToAddTransaction(TransactionType type) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddTransactionPage(initialType: type)),
    ).then((_) => _loadData());
  }

  void _showDeleteConfirmation(Transaction transaction) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: const Text('Bạn có chắc muốn xóa giao dịch này?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () {
              context.read<TransactionBloc>().add(
                DeleteTransaction(transaction.id),
              );
              Future.delayed(const Duration(milliseconds: 100), () {
                context.read<WalletBloc>().add(LoadWallets());
                context.read<BudgetBloc>().add(LoadBudgets());
              });
              Navigator.pop(dialogContext);
            },
            child: const Text('Xóa', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => _loadData(),
          child: BlocBuilder<TransactionBloc, TransactionState>(
            builder: (context, transactionState) {
              return BlocBuilder<WalletBloc, WalletState>(
                builder: (context, walletState) {
                  return BlocBuilder<CategoryBloc, CategoryState>(
                    builder: (context, categoryState) {
                      if (transactionState.status ==
                              TransactionStatus.loading ||
                          walletState.status == WalletStatus.loading) {
                        return const LoadingIndicator();
                      }

                      return CustomScrollView(
                        slivers: [
                          SliverAppBar(
                            floating: true,
                            title: const Text(AppStrings.appName),
                          ),
                          SliverToBoxAdapter(
                            child: Column(
                              children: [
                                BalanceCard(
                                  totalBalance: walletState.totalBalance,
                                  totalIncome: transactionState.totalIncome,
                                  totalExpense: transactionState.totalExpense,
                                  period: AppStrings.thisMonth,
                                ),
                                const SizedBox(height: 8),
                                QuickActions(
                                  onAddTransaction: _navigateToAddTransaction,
                                ),
                                const SizedBox(height: 24),
                                // Wallet section
                                _buildWalletSection(walletState),
                                const SizedBox(height: 24),
                                // Savings Goals section
                                _buildSavingsSection(),
                                const SizedBox(height: 24),
                                // Recurring Transactions section
                                _buildRecurringSection(categoryState),
                                const SizedBox(height: 24),
                                RecentTransactions(
                                  transactions:
                                      transactionState.filteredTransactions,
                                  categories: categoryState.categories,
                                  onViewAll: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            const TransactionsPage(),
                                      ),
                                    ).then((_) => _loadData());
                                  },
                                  onTransactionTap: (transaction) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => AddTransactionPage(
                                          transaction: transaction,
                                        ),
                                      ),
                                    ).then((_) => _loadData());
                                  },
                                  onEdit: (transaction) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => AddTransactionPage(
                                          transaction: transaction,
                                        ),
                                      ),
                                    ).then((_) => _loadData());
                                  },
                                  onDelete: _showDeleteConfirmation,
                                ),
                                const SizedBox(height: 100),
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
        ),
      ),
    );
  }

  Widget _buildWalletSection(WalletState walletState) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Ví của tôi',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const WalletPage()),
                  ).then((_) => _loadData());
                },
                child: const Text('Xem tất cả'),
              ),
            ],
          ),
        ),
        if (walletState.wallets.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: AppCard(
              margin: EdgeInsets.zero,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const WalletPage()),
                ).then((_) => _loadData());
              },
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.add_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Text('Thêm ví đầu tiên'),
                ],
              ),
            ),
          )
        else
          SizedBox(
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: walletState.wallets.length,
              itemBuilder: (context, index) {
                final wallet = walletState.wallets[index];
                return Container(
                  width: 160,
                  margin: EdgeInsets.only(
                    right: index < walletState.wallets.length - 1 ? 12 : 0,
                  ),
                  child: AppCard(
                    margin: EdgeInsets.zero,
                    padding: const EdgeInsets.all(12),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const WalletPage()),
                      ).then((_) => _loadData());
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: wallet.color.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                Icons.account_balance_wallet_rounded,
                                color: wallet.color,
                                size: 18,
                              ),
                            ),
                            const Spacer(),
                            if (wallet.isDefault)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(
                                    alpha: 0.1,
                                  ),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  '✓',
                                  style: TextStyle(
                                    color: AppColors.primary,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const Spacer(),
                        Text(
                          wallet.name,
                          style: Theme.of(context).textTheme.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          wallet.balance.compactCurrency,
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: wallet.balance >= 0
                                    ? null
                                    : AppColors.error,
                              ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildSavingsSection() {
    return BlocBuilder<SavingsBloc, SavingsState>(
      builder: (context, state) {
        if (state.activeGoals.isEmpty) return const SizedBox.shrink();

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Mục tiêu tiết kiệm',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SavingsPage()),
                      ).then((_) => _loadData());
                    },
                    child: const Text('Xem tất cả'),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 120,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: state.activeGoals.length > 3
                    ? 3
                    : state.activeGoals.length,
                itemBuilder: (context, index) {
                  final goal = state.activeGoals[index];
                  return Container(
                    width: 200,
                    margin: EdgeInsets.only(right: index < 2 ? 12 : 0),
                    child: AppCard(
                      margin: EdgeInsets.zero,
                      padding: const EdgeInsets.all(12),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SavingsPage(),
                          ),
                        ).then((_) => _loadData());
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: goal.color.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  Icons.savings_rounded,
                                  color: goal.color,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  goal.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: goal.progress.clamp(0.0, 1.0),
                              backgroundColor: AppColors.textLight.withValues(
                                alpha: 0.2,
                              ),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                goal.color,
                              ),
                              minHeight: 6,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                goal.currentAmount.compactCurrency,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: goal.color,
                                ),
                              ),
                              Text(
                                '${goal.percentComplete.toStringAsFixed(0)}%',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildRecurringSection(CategoryState categoryState) {
    return BlocBuilder<RecurringBloc, RecurringState>(
      builder: (context, state) {
        if (state.dueTransactions.isEmpty &&
            state.recurringTransactions.isEmpty) {
          return const SizedBox.shrink();
        }

        final displayList = state.dueTransactions.isNotEmpty
            ? state.dueTransactions
            : state.recurringTransactions.take(3).toList();

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(
                        'Giao dịch định kỳ',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      if (state.dueTransactions.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.warning,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${state.dueTransactions.length}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const RecurringPage(),
                        ),
                      ).then((_) => _loadData());
                    },
                    child: const Text('Xem tất cả'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            ...displayList.map((recurring) {
              final category = categoryState.categories
                  .cast<Category?>()
                  .firstWhere(
                    (c) => c?.id == recurring.categoryId,
                    orElse: () => null,
                  );

              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                child: AppCard(
                  margin: EdgeInsets.zero,
                  padding: const EdgeInsets.all(12),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const RecurringPage()),
                    ).then((_) => _loadData());
                  },
                  child: Row(
                    children: [
                      if (category != null)
                        CategoryIcon(category: category, size: 40)
                      else
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.textLight.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.repeat_rounded, size: 20),
                        ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              recurring.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              recurring.isDueToday
                                  ? 'Hôm nay'
                                  : recurring.isOverdue
                                  ? 'Quá hạn'
                                  : recurring.nextExecuteDate.formatted,
                              style: TextStyle(
                                fontSize: 12,
                                color:
                                    recurring.isDueToday || recurring.isOverdue
                                    ? AppColors.warning
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        recurring.amount.currencyFormat,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: recurring.type == TransactionType.income
                              ? AppColors.success
                              : AppColors.error,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }
}
