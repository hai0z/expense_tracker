import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/extensions.dart';
import '../../../domain/entities/category.dart';
import '../../../domain/entities/transaction.dart';
import '../common/amount_display.dart';
import '../common/category_icon.dart';

class TransactionItem extends StatelessWidget {
  final Transaction transaction;
  final Category? category;
  final String? fromWalletName;
  final String? toWalletName;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const TransactionItem({
    super.key,
    required this.transaction,
    this.category,
    this.fromWalletName,
    this.toWalletName,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  bool get isTransfer => transaction.type == TransactionType.transfer;

  @override
  Widget build(BuildContext context) {
    return Slidable(
      endActionPane: ActionPane(
        motion: const ScrollMotion(),
        children: [
          SlidableAction(
            onPressed: (_) => onEdit?.call(),
            backgroundColor: AppColors.info,
            foregroundColor: Colors.white,
            icon: Icons.edit_rounded,
            label: 'Sửa',
            borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(12),
            ),
          ),
          SlidableAction(
            onPressed: (_) => onDelete?.call(),
            backgroundColor: AppColors.error,
            foregroundColor: Colors.white,
            icon: Icons.delete_rounded,
            label: 'Xóa',
            borderRadius: const BorderRadius.horizontal(
              right: Radius.circular(12),
            ),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                _buildIcon(context),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _getTitle(),
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w500),
                      ),
                      if (_getSubtitle() != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          _getSubtitle()!,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: AppColors.textSecondary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    AmountDisplay(
                      amount: transaction.amount,
                      type: transaction.type,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      transaction.date.isToday
                          ? 'Hôm nay'
                          : transaction.date.isYesterday
                          ? 'Hôm qua'
                          : transaction.date.dayMonth,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textLight,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIcon(BuildContext context) {
    if (isTransfer) {
      return Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.info.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.swap_horiz_rounded, color: AppColors.info),
      );
    }

    if (category != null) {
      return CategoryIcon(category: category!);
    }

    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: AppColors.textLight.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Icon(Icons.category_rounded, color: AppColors.textLight),
    );
  }

  String _getTitle() {
    if (isTransfer) {
      return 'Chuyển khoản';
    }
    return category?.name ?? 'Không xác định';
  }

  String? _getSubtitle() {
    if (isTransfer) {
      if (fromWalletName != null && toWalletName != null) {
        return '$fromWalletName → $toWalletName';
      }
      return transaction.note;
    }
    return transaction.note?.isNotEmpty == true ? transaction.note : null;
  }
}
