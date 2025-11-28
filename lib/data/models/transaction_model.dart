import 'package:realm/realm.dart';
import '../../domain/entities/transaction.dart' as entity;

part 'transaction_model.realm.dart';

@RealmModel()
class _TransactionModel {
  @PrimaryKey()
  late String id;
  late double amount;
  late String type; // income, expense, transfer
  late String categoryId;
  late String walletId;
  late String? toWalletId;
  late DateTime date;
  late String? note;
  late String? imagePath;
  late DateTime createdAt;
  late DateTime updatedAt;
}

extension TransactionModelMapper on TransactionModel {
  entity.Transaction toEntity() {
    return entity.Transaction(
      id: id,
      amount: amount,
      type: entity.TransactionType.values.firstWhere(
        (e) => e.name == type,
        orElse: () => entity.TransactionType.expense,
      ),
      categoryId: categoryId,
      walletId: walletId,
      toWalletId: toWalletId,
      date: date,
      note: note,
      imagePath: imagePath,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

extension TransactionEntityMapper on entity.Transaction {
  TransactionModel toModel() {
    return TransactionModel(
      id,
      amount,
      type.name,
      categoryId,
      walletId,
      date,
      createdAt,
      updatedAt,
      toWalletId: toWalletId,
      note: note,
      imagePath: imagePath,
    );
  }
}
