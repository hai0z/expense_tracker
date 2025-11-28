import 'package:realm/realm.dart';
import '../../domain/entities/recurring_transaction.dart';
import '../../domain/entities/transaction.dart';

part 'recurring_transaction_model.realm.dart';

@RealmModel()
class _RecurringTransactionModel {
  @PrimaryKey()
  late String id;
  late String name;
  late double amount;
  late String type;
  late String categoryId;
  late String walletId;
  late String? toWalletId;
  late String? note;
  late String frequency;
  late DateTime startDate;
  late DateTime? endDate;
  late DateTime? lastExecutedDate;
  late DateTime nextExecuteDate;
  late bool isActive;
  late DateTime createdAt;
  late DateTime updatedAt;
}

extension RecurringTransactionModelMapper on RecurringTransactionModel {
  RecurringTransaction toEntity() {
    return RecurringTransaction(
      id: id,
      name: name,
      amount: amount,
      type: TransactionType.values.firstWhere(
        (e) => e.name == type,
        orElse: () => TransactionType.expense,
      ),
      categoryId: categoryId,
      walletId: walletId,
      toWalletId: toWalletId,
      note: note,
      frequency: RecurringFrequency.values.firstWhere(
        (e) => e.name == frequency,
        orElse: () => RecurringFrequency.monthly,
      ),
      startDate: startDate,
      endDate: endDate,
      lastExecutedDate: lastExecutedDate,
      nextExecuteDate: nextExecuteDate,
      isActive: isActive,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

extension RecurringTransactionEntityMapper on RecurringTransaction {
  RecurringTransactionModel toModel() {
    return RecurringTransactionModel(
      id,
      name,
      amount,
      type.name,
      categoryId,
      walletId,
      frequency.name,
      startDate,
      nextExecuteDate,
      isActive,
      createdAt,
      updatedAt,
      toWalletId: toWalletId,
      note: note,
      endDate: endDate,
      lastExecutedDate: lastExecutedDate,
    );
  }
}
