import '../entities/recurring_transaction.dart';

abstract class RecurringTransactionRepository {
  Future<List<RecurringTransaction>> getAllRecurringTransactions();
  Future<List<RecurringTransaction>> getActiveRecurringTransactions();
  Future<List<RecurringTransaction>> getDueRecurringTransactions();
  Future<RecurringTransaction?> getRecurringTransactionById(String id);
  Future<void> addRecurringTransaction(RecurringTransaction recurring);
  Future<void> updateRecurringTransaction(RecurringTransaction recurring);
  Future<void> deleteRecurringTransaction(String id);
  Future<void> markAsExecuted(String id, DateTime executedDate);
}
