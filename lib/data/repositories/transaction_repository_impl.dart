import '../../domain/entities/transaction.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../datasources/realm_database.dart';
import '../models/transaction_model.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  final RealmDatabase _database;

  TransactionRepositoryImpl(this._database);

  @override
  Future<List<Transaction>> getAllTransactions() async {
    final results = _database.findAll<TransactionModel>();
    return results.map((e) => e.toEntity()).toList();
  }

  @override
  Future<Transaction?> getTransactionById(String id) async {
    final model = _database.findById<TransactionModel>(id);
    return model?.toEntity();
  }

  @override
  Future<List<Transaction>> getTransactionsByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    final results = _database.query<TransactionModel>(
      'date >= \$0 AND date <= \$1 SORT(date DESC)',
      [start, end],
    );
    return results.map((e) => e.toEntity()).toList();
  }

  @override
  Future<List<Transaction>> getTransactionsByCategory(String categoryId) async {
    final results = _database.query<TransactionModel>(
      'categoryId == \$0 SORT(date DESC)',
      [categoryId],
    );
    return results.map((e) => e.toEntity()).toList();
  }

  @override
  Future<List<Transaction>> getTransactionsByWallet(String walletId) async {
    final results = _database.query<TransactionModel>(
      'walletId == \$0 OR toWalletId == \$0 SORT(date DESC)',
      [walletId],
    );
    return results.map((e) => e.toEntity()).toList();
  }

  @override
  Future<List<Transaction>> getTransactionsByType(TransactionType type) async {
    final results = _database.query<TransactionModel>(
      'type == \$0 SORT(date DESC)',
      [type.name],
    );
    return results.map((e) => e.toEntity()).toList();
  }

  @override
  Future<void> addTransaction(Transaction transaction) async {
    _database.add(transaction.toModel());
  }

  @override
  Future<void> updateTransaction(Transaction transaction) async {
    _database.update(transaction.toModel());
  }

  @override
  Future<void> deleteTransaction(String id) async {
    _database.deleteById<TransactionModel>(id);
  }

  @override
  Future<double> getTotalByType(
    TransactionType type,
    DateTime start,
    DateTime end,
  ) async {
    final results = _database.query<TransactionModel>(
      'type == \$0 AND date >= \$1 AND date <= \$2',
      [type.name, start, end],
    );
    double total = 0.0;
    for (final t in results) {
      total += t.amount;
    }
    return total;
  }

  @override
  Future<Map<String, double>> getTotalByCategory(
    TransactionType type,
    DateTime start,
    DateTime end,
  ) async {
    final results = _database.query<TransactionModel>(
      'type == \$0 AND date >= \$1 AND date <= \$2',
      [type.name, start, end],
    );

    final Map<String, double> totals = {};
    for (final t in results) {
      totals[t.categoryId] = (totals[t.categoryId] ?? 0) + t.amount;
    }
    return totals;
  }

  @override
  Stream<List<Transaction>> watchTransactions() {
    return _database.findAll<TransactionModel>().changes.map(
      (changes) => changes.results.map((e) => e.toEntity()).toList(),
    );
  }
}
