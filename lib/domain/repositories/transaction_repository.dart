import '../entities/transaction.dart';

abstract class TransactionRepository {
  Future<List<Transaction>> getAllTransactions();
  Future<Transaction?> getTransactionById(String id);
  Future<List<Transaction>> getTransactionsByDateRange(
    DateTime start,
    DateTime end,
  );
  Future<List<Transaction>> getTransactionsByCategory(String categoryId);
  Future<List<Transaction>> getTransactionsByWallet(String walletId);
  Future<List<Transaction>> getTransactionsByType(TransactionType type);
  Future<void> addTransaction(Transaction transaction);
  Future<void> updateTransaction(Transaction transaction);
  Future<void> deleteTransaction(String id);
  Future<double> getTotalByType(
    TransactionType type,
    DateTime start,
    DateTime end,
  );
  Future<Map<String, double>> getTotalByCategory(
    TransactionType type,
    DateTime start,
    DateTime end,
  );
  Stream<List<Transaction>> watchTransactions();
}
