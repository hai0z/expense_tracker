import '../datasources/realm_database.dart';
import '../models/recurring_transaction_model.dart';
import '../../domain/entities/recurring_transaction.dart';
import '../../domain/repositories/recurring_transaction_repository.dart';

class RecurringTransactionRepositoryImpl
    implements RecurringTransactionRepository {
  final RealmDatabase _database;

  RecurringTransactionRepositoryImpl(this._database);

  @override
  Future<List<RecurringTransaction>> getAllRecurringTransactions() async {
    final models = _database.findAll<RecurringTransactionModel>();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<RecurringTransaction>> getActiveRecurringTransactions() async {
    final models = _database.query<RecurringTransactionModel>(
      'isActive == true',
    );
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<RecurringTransaction>> getDueRecurringTransactions() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day, 23, 59, 59);
    final models = _database.query<RecurringTransactionModel>(
      'isActive == true AND nextExecuteDate <= \$0',
      [today],
    );
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<RecurringTransaction?> getRecurringTransactionById(String id) async {
    final model = _database.findById<RecurringTransactionModel>(id);
    return model?.toEntity();
  }

  @override
  Future<void> addRecurringTransaction(RecurringTransaction recurring) async {
    _database.add(recurring.toModel());
  }

  @override
  Future<void> updateRecurringTransaction(
    RecurringTransaction recurring,
  ) async {
    _database.update(recurring.toModel());
  }

  @override
  Future<void> deleteRecurringTransaction(String id) async {
    _database.deleteById<RecurringTransactionModel>(id);
  }

  @override
  Future<void> markAsExecuted(String id, DateTime executedDate) async {
    final model = _database.findById<RecurringTransactionModel>(id);
    if (model != null) {
      final entity = model.toEntity();
      final nextDate = entity
          .copyWith(lastExecutedDate: executedDate)
          .calculateNextExecuteDate();

      // Check if end date is reached
      bool isActive = entity.isActive;
      if (entity.endDate != null && nextDate.isAfter(entity.endDate!)) {
        isActive = false;
      }

      final updated = entity.copyWith(
        lastExecutedDate: executedDate,
        nextExecuteDate: nextDate,
        isActive: isActive,
        updatedAt: DateTime.now(),
      );
      _database.update(updated.toModel());
    }
  }
}
