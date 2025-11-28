import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/extensions.dart';
import '../../../domain/entities/transaction.dart';

class AmountDisplay extends StatelessWidget {
  final double amount;
  final TransactionType? type;
  final TextStyle? style;
  final bool showSign;
  final bool compact;

  const AmountDisplay({
    super.key,
    required this.amount,
    this.type,
    this.style,
    this.showSign = true,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    Color color;
    String prefix = '';

    if (type == TransactionType.income) {
      color = AppColors.success;
      if (showSign) prefix = '+';
    } else if (type == TransactionType.expense) {
      color = AppColors.error;
      if (showSign) prefix = '-';
    } else if (type == TransactionType.transfer) {
      color = AppColors.info;
      // Không có dấu + hay - cho chuyển khoản
    } else {
      color =
          Theme.of(context).textTheme.bodyLarge?.color ?? AppColors.textPrimary;
    }

    final displayAmount = compact
        ? amount.compactCurrency
        : amount.currencyFormat;

    return Text(
      '$prefix$displayAmount',
      style: (style ?? Theme.of(context).textTheme.titleMedium)?.copyWith(
        color: color,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
