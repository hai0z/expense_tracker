import '../entities/recurring_transaction.dart';

abstract class RecurringTransactionRepository {
  Future<List<RecurringTransaction>> getAllRecurringTransactions();
  Future<List<RecurringTransaction>> getActiveRecurringTransactions();
  Future<RecurringTransaction?> getRecurringTransactionById(String id);
  Future<void> addRecurringTransaction(RecurringTransaction transaction);
  Future<void> updateRecurringTransaction(RecurringTransaction transaction);
  Future<void> deleteRecurringTransaction(String id);
  Future<List<RecurringTransaction>> getDueRecurringTransactions();
  Future<void> markAsExecuted(String id, DateTime executedAt);
}
