import 'package:equatable/equatable.dart';
import 'transaction.dart';

enum RecurringFrequency { daily, weekly, biweekly, monthly, yearly }

class RecurringTransaction extends Equatable {
  final String id;
  final String name;
  final double amount;
  final TransactionType type;
  final String categoryId;
  final String walletId;
  final String? toWalletId;
  final String? note;
  final RecurringFrequency frequency;
  final DateTime startDate;
  final DateTime? endDate;
  final DateTime? lastExecutedDate;
  final DateTime nextExecuteDate;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  const RecurringTransaction({
    required this.id,
    required this.name,
    required this.amount,
    required this.type,
    required this.categoryId,
    required this.walletId,
    this.toWalletId,
    this.note,
    required this.frequency,
    required this.startDate,
    this.endDate,
    this.lastExecutedDate,
    required this.nextExecuteDate,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  String get frequencyLabel {
    switch (frequency) {
      case RecurringFrequency.daily:
        return 'Hàng ngày';
      case RecurringFrequency.weekly:
        return 'Hàng tuần';
      case RecurringFrequency.biweekly:
        return 'Hai tuần một lần';
      case RecurringFrequency.monthly:
        return 'Hàng tháng';
      case RecurringFrequency.yearly:
        return 'Hàng năm';
    }
  }

  DateTime calculateNextExecuteDate() {
    final base = lastExecutedDate ?? startDate;
    switch (frequency) {
      case RecurringFrequency.daily:
        return base.add(const Duration(days: 1));
      case RecurringFrequency.weekly:
        return base.add(const Duration(days: 7));
      case RecurringFrequency.biweekly:
        return base.add(const Duration(days: 14));
      case RecurringFrequency.monthly:
        return DateTime(base.year, base.month + 1, base.day);
      case RecurringFrequency.yearly:
        return DateTime(base.year + 1, base.month, base.day);
    }
  }

  bool get isDueToday {
    final now = DateTime.now();
    return nextExecuteDate.year == now.year &&
        nextExecuteDate.month == now.month &&
        nextExecuteDate.day == now.day;
  }

  bool get isOverdue {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final nextDate = DateTime(
      nextExecuteDate.year,
      nextExecuteDate.month,
      nextExecuteDate.day,
    );
    return nextDate.isBefore(today);
  }

  RecurringTransaction copyWith({
    String? id,
    String? name,
    double? amount,
    TransactionType? type,
    String? categoryId,
    String? walletId,
    String? toWalletId,
    String? note,
    RecurringFrequency? frequency,
    DateTime? startDate,
    DateTime? endDate,
    DateTime? lastExecutedDate,
    DateTime? nextExecuteDate,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return RecurringTransaction(
      id: id ?? this.id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      categoryId: categoryId ?? this.categoryId,
      walletId: walletId ?? this.walletId,
      toWalletId: toWalletId ?? this.toWalletId,
      note: note ?? this.note,
      frequency: frequency ?? this.frequency,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      lastExecutedDate: lastExecutedDate ?? this.lastExecutedDate,
      nextExecuteDate: nextExecuteDate ?? this.nextExecuteDate,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    amount,
    type,
    categoryId,
    walletId,
    toWalletId,
    note,
    frequency,
    startDate,
    endDate,
    lastExecutedDate,
    nextExecuteDate,
    isActive,
    createdAt,
    updatedAt,
  ];
}
