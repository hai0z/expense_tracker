import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/extensions.dart';
import '../../../domain/entities/transaction.dart';
import '../../blocs/budget/budget_bloc.dart';
import '../../blocs/category/category_bloc.dart';
import '../../blocs/transaction/transaction_bloc.dart';
import '../../blocs/wallet/wallet_bloc.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../widgets/transaction/transaction_item.dart';
import 'add_transaction_page.dart';

class TransactionsPage extends StatefulWidget {
  const TransactionsPage({super.key});

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  TransactionType? _filterType;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<TransactionBloc>().add(LoadTransactions());
    context.read<CategoryBloc>().add(LoadCategories());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Lọc giao dịch',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() => _filterType = null);
                      context.read<TransactionBloc>().add(
                        const FilterTransactions(),
                      );
                      Navigator.pop(context);
                    },
                    child: const Text('Xóa bộ lọc'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Loại giao dịch',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('Tất cả'),
                    selected: _filterType == null,
                    onSelected: (selected) {
                      setModalState(() => _filterType = null);
                    },
                  ),
                  ...TransactionType.values.map((type) {
                    String label;
                    switch (type) {
                      case TransactionType.expense:
                        label = 'Chi tiêu';
                        break;
                      case TransactionType.income:
                        label = 'Thu nhập';
                        break;
                      case TransactionType.transfer:
                        label = 'Chuyển khoản';
                        break;
                    }
                    return ChoiceChip(
                      label: Text(label),
                      selected: _filterType == type,
                      onSelected: (selected) {
                        setModalState(() => _filterType = type);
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
                    setState(() {});
                    context.read<TransactionBloc>().add(
                      FilterTransactions(type: _filterType),
                    );
                    Navigator.pop(context);
                  },
                  child: const Text('Áp dụng'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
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
              // Reload wallets và budgets sau khi xóa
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
      appBar: AppBar(
        title: const Text(AppStrings.transactions),
        actions: [
          IconButton(
            icon: Badge(
              isLabelVisible: _filterType != null,
              child: const Icon(Icons.filter_list_rounded),
            ),
            onPressed: _showFilterSheet,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddTransactionPage()),
          ).then((_) {
            context.read<TransactionBloc>().add(LoadTransactions());
          });
        },
        child: const Icon(Icons.add_rounded),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Tìm kiếm giao dịch...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _searchController.clear();
                          context.read<TransactionBloc>().add(
                            const SearchTransactions(''),
                          );
                        },
                      )
                    : null,
              ),
              onChanged: (value) {
                context.read<TransactionBloc>().add(SearchTransactions(value));
              },
            ),
          ),
          Expanded(
            child: BlocBuilder<TransactionBloc, TransactionState>(
              builder: (context, transactionState) {
                return BlocBuilder<CategoryBloc, CategoryState>(
                  builder: (context, categoryState) {
                    if (transactionState.status == TransactionStatus.loading) {
                      return const LoadingIndicator();
                    }

                    final transactions = transactionState.filteredTransactions;

                    if (transactions.isEmpty) {
                      return EmptyState(
                        icon: AppIcons.transactions,
                        title: 'Chưa có giao dịch',
                        subtitle: 'Thêm giao dịch đầu tiên của bạn',
                        action: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AddTransactionPage(),
                              ),
                            );
                          },
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('Thêm giao dịch'),
                        ),
                      );
                    }

                    // Group transactions by date
                    final grouped = transactions.groupBy(
                      (t) => DateTime(t.date.year, t.date.month, t.date.day),
                    );
                    final sortedDates = grouped.keys.toList()
                      ..sort((a, b) => b.compareTo(a));

                    return RefreshIndicator(
                      onRefresh: () async {
                        context.read<TransactionBloc>().add(LoadTransactions());
                      },
                      child: ListView.builder(
                        padding: const EdgeInsets.only(bottom: 100),
                        itemCount: sortedDates.length,
                        itemBuilder: (context, index) {
                          final date = sortedDates[index];
                          final dayTransactions = grouped[date]!;
                          final dayTotal = dayTransactions.fold(0.0, (sum, t) {
                            if (t.type == TransactionType.income) {
                              return sum + t.amount;
                            } else if (t.type == TransactionType.expense) {
                              return sum - t.amount;
                            }
                            return sum;
                          });

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      date.isToday
                                          ? 'Hôm nay'
                                          : date.isYesterday
                                          ? 'Hôm qua'
                                          : date.formatted,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall
                                          ?.copyWith(
                                            color: AppColors.textSecondary,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                    Text(
                                      '${dayTotal >= 0 ? '+' : ''}${dayTotal.currencyFormat}',
                                      style: TextStyle(
                                        color: dayTotal >= 0
                                            ? AppColors.success
                                            : AppColors.error,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Card(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                child: Column(
                                  children: dayTransactions.map((transaction) {
                                    final category = categoryState.categories
                                        .cast()
                                        .firstWhere(
                                          (c) => c.id == transaction.categoryId,
                                          orElse: () => null,
                                        );
                                    return TransactionItem(
                                      transaction: transaction,
                                      category: category,
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => AddTransactionPage(
                                              transaction: transaction,
                                            ),
                                          ),
                                        ).then((_) {
                                          context.read<TransactionBloc>().add(
                                            LoadTransactions(),
                                          );
                                        });
                                      },
                                      onEdit: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => AddTransactionPage(
                                              transaction: transaction,
                                            ),
                                          ),
                                        ).then((_) {
                                          context.read<TransactionBloc>().add(
                                            LoadTransactions(),
                                          );
                                        });
                                      },
                                      onDelete: () =>
                                          _showDeleteConfirmation(transaction),
                                    );
                                  }).toList(),
                                ),
                              ),
                              const SizedBox(height: 8),
                            ],
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
