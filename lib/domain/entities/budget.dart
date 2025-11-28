import 'package:equatable/equatable.dart';

enum BudgetPeriod { daily, weekly, monthly, yearly, custom }

class Budget extends Equatable {
  final String id;
  final String name;
  final double amount;
  final double spent;
  final String? categoryId; // null means all categories
  final String? walletId; // null means all wallets
  final BudgetPeriod period;
  final DateTime startDate;
  final DateTime endDate;
  final bool isActive;
  final bool notifyOnExceed;
  final double notifyAtPercent;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Budget({
    required this.id,
    required this.name,
    required this.amount,
    this.spent = 0,
    this.categoryId,
    this.walletId,
    required this.period,
    required this.startDate,
    required this.endDate,
    this.isActive = true,
    this.notifyOnExceed = true,
    this.notifyAtPercent = 80,
    required this.createdAt,
    required this.updatedAt,
  });

  double get remaining => amount - spent;
  double get percentUsed => amount > 0 ? (spent / amount) * 100 : 0;
  bool get isOverBudget => spent > amount;

  Budget copyWith({
    String? id,
    String? name,
    double? amount,
    double? spent,
    String? categoryId,
    String? walletId,
    BudgetPeriod? period,
    DateTime? startDate,
    DateTime? endDate,
    bool? isActive,
    bool? notifyOnExceed,
    double? notifyAtPercent,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Budget(
      id: id ?? this.id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      spent: spent ?? this.spent,
      categoryId: categoryId ?? this.categoryId,
      walletId: walletId ?? this.walletId,
      period: period ?? this.period,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isActive: isActive ?? this.isActive,
      notifyOnExceed: notifyOnExceed ?? this.notifyOnExceed,
      notifyAtPercent: notifyAtPercent ?? this.notifyAtPercent,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  String get periodLabel {
    switch (period) {
      case BudgetPeriod.daily:
        return 'Hàng ngày';
      case BudgetPeriod.weekly:
        return 'Hàng tuần';
      case BudgetPeriod.monthly:
        return 'Hàng tháng';
      case BudgetPeriod.yearly:
        return 'Hàng năm';
      case BudgetPeriod.custom:
        return 'Tùy chỉnh';
    }
  }

  @override
  List<Object?> get props => [
    id,
    name,
    amount,
    spent,
    categoryId,
    walletId,
    period,
    startDate,
    endDate,
    isActive,
    notifyOnExceed,
    notifyAtPercent,
    createdAt,
    updatedAt,
  ];
}
