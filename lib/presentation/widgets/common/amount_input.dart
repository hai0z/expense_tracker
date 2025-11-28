import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';

/// Custom TextInputFormatter để format số tiền với dấu phân cách
class ThousandsSeparatorInputFormatter extends TextInputFormatter {
  final NumberFormat _formatter = NumberFormat('#,###', 'vi_VN');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
      return newValue;
    }

    // Chỉ giữ lại số
    final numericString = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (numericString.isEmpty) {
      return const TextEditingValue(text: '');
    }

    final number = int.tryParse(numericString) ?? 0;
    final formatted = _formatter.format(number);

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class AmountInput extends StatelessWidget {
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final ValueChanged<double>? onAmountChanged;

  const AmountInput({
    super.key,
    required this.controller,
    this.validator,
    this.onAmountChanged,
  });

  // Các mức gợi ý nhanh
  static const List<int> quickAmounts = [
    10000, // 10K
    20000, // 20K
    50000, // 50K
    100000, // 100K
    200000, // 200K
    500000, // 500K
    1000000, // 1M
    2000000, // 2M
    5000000, // 5M
  ];

  String _formatQuickAmount(int amount) {
    if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(0)}M';
    } else {
      return '${(amount / 1000).toStringAsFixed(0)}K';
    }
  }

  void _setAmount(int amount) {
    final formatter = NumberFormat('#,###', 'vi_VN');
    controller.text = formatter.format(amount);
    onAmountChanged?.call(amount.toDouble());
  }

  void _addAmount(int amount) {
    final currentText = controller.text.replaceAll(RegExp(r'[^0-9]'), '');
    final currentAmount = int.tryParse(currentText) ?? 0;
    final newAmount = currentAmount + amount;
    _setAmount(newAmount);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Input field
        Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color,
            borderRadius: BorderRadius.circular(16),
          ),
          child: TextFormField(
            controller: controller,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              ThousandsSeparatorInputFormatter(),
            ],
            style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
            decoration: InputDecoration(
              hintText: '0',
              hintStyle: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: AppColors.textLight,
              ),
              suffixText: '₫',
              suffixStyle: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
            validator: validator,
          ),
        ),
        const SizedBox(height: 12),
        // Quick amount tags
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: quickAmounts.map((amount) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: _QuickAmountChip(
                  label: _formatQuickAmount(amount),
                  onTap: () => _setAmount(amount),
                  onLongPress: () => _addAmount(amount),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Nhấn để chọn • Giữ để cộng thêm',
          style: TextStyle(fontSize: 11, color: AppColors.textLight),
        ),
      ],
    );
  }
}

class _QuickAmountChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _QuickAmountChip({
    required this.label,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            label,
            style: TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }
}
