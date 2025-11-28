import 'package:flutter/material.dart';
import '../../../core/constants/app_icons.dart';
import '../../../domain/entities/category.dart';
import '../../../domain/entities/transaction.dart';
import '../common/app_card.dart';
import '../common/empty_state.dart';
import '../common/section_header.dart';
import '../transaction/transaction_item.dart';

class RecentTransactions extends StatelessWidget {
  final List<Transaction> transactions;
  final List<Category> categories;
  final VoidCallback? onViewAll;
  final Function(Transaction)? onTransactionTap;
  final Function(Transaction)? onEdit;
  final Function(Transaction)? onDelete;

  const RecentTransactions({
    super.key,
    required this.transactions,
    required this.categories,
    this.onViewAll,
    this.onTransactionTap,
    this.onEdit,
    this.onDelete,
  });

  Category? _getCategoryById(String id) {
    try {
      return categories.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SectionHeader(
          title: 'Giao dịch gần đây',
          actionText: 'Xem tất cả',
          onActionTap: onViewAll,
        ),
        if (transactions.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: EmptyState(
              icon: AppIcons.transactions,
              title: 'Chưa có giao dịch',
              subtitle: 'Thêm giao dịch đầu tiên của bạn',
            ),
          )
        else
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: transactions.take(5).length,
              separatorBuilder: (_, __) => const Divider(height: 1, indent: 68),
              itemBuilder: (context, index) {
                final transaction = transactions[index];
                final category = _getCategoryById(transaction.categoryId);
                return TransactionItem(
                  transaction: transaction,
                  category: category,
                  onTap: () => onTransactionTap?.call(transaction),
                  onEdit: () => onEdit?.call(transaction),
                  onDelete: () => onDelete?.call(transaction),
                );
              },
            ),
          ),
      ],
    );
  }
}
