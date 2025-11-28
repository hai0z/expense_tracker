import '../../domain/entities/budget.dart';
import '../../domain/entities/transaction.dart' as entity;
import '../../domain/repositories/budget_repository.dart';
import '../datasources/realm_database.dart';
import '../models/budget_model.dart';
import '../models/transaction_model.dart';

class BudgetRepositoryImpl implements BudgetRepository {
  final RealmDatabase _database;

  BudgetRepositoryImpl(this._database);

  @override
  Future<List<Budget>> getAllBudgets() async {
    final results = _database.findAll<BudgetModel>();
    final budgets = <Budget>[];
    for (final model in results) {
      final spent = await _calculateSpentForBudget(model);
      budgets.add(model.toEntity().copyWith(spent: spent));
    }
    return budgets;
  }

  @override
  Future<List<Budget>> getActiveBudgets() async {
    final now = DateTime.now();
    final results = _database.query<BudgetModel>(
      'isActive == true AND startDate <= \$0 AND endDate >= \$0',
      [now],
    );
    final budgets = <Budget>[];
    for (final model in results) {
      final spent = await _calculateSpentForBudget(model);
      budgets.add(model.toEntity().copyWith(spent: spent));
    }
    return budgets;
  }

  @override
  Future<Budget?> getBudgetById(String id) async {
    final model = _database.findById<BudgetModel>(id);
    if (model == null) return null;
    final spent = await _calculateSpentForBudget(model);
    return model.toEntity().copyWith(spent: spent);
  }

  @override
  Future<List<Budget>> getBudgetsByCategory(String categoryId) async {
    final results = _database.query<BudgetModel>('categoryId == \$0', [
      categoryId,
    ]);
    final budgets = <Budget>[];
    for (final model in results) {
      final spent = await _calculateSpentForBudget(model);
      budgets.add(model.toEntity().copyWith(spent: spent));
    }
    return budgets;
  }

  @override
  Future<void> addBudget(Budget budget) async {
    _database.add(budget.toModel());
  }

  @override
  Future<void> updateBudget(Budget budget) async {
    _database.update(budget.toModel());
  }

  @override
  Future<void> deleteBudget(String id) async {
    _database.deleteById<BudgetModel>(id);
  }

  @override
  Future<void> updateSpent(String id, double spent) async {
    final model = _database.findById<BudgetModel>(id);
    if (model != null) {
      _database.realm.write(() {
        model.spent = spent;
        model.updatedAt = DateTime.now();
      });
    }
  }

  @override
  Future<void> recalculateAllBudgets() async {
    final budgets = _database.findAll<BudgetModel>();
    for (final budget in budgets) {
      final spent = await _calculateSpentForBudget(budget);
      _database.realm.write(() {
        budget.spent = spent;
        budget.updatedAt = DateTime.now();
      });
    }
  }

  /// Tính tổng chi tiêu thực tế cho một ngân sách
  Future<double> _calculateSpentForBudget(BudgetModel budget) async {
    String query;
    List<Object?> args;

    if (budget.categoryId != null) {
      // Ngân sách theo danh mục cụ thể
      query =
          'type == \$0 AND categoryId == \$1 AND date >= \$2 AND date <= \$3';
      args = [
        entity.TransactionType.expense.name,
        budget.categoryId,
        budget.startDate,
        budget.endDate,
      ];
    } else {
      // Ngân sách tổng (tất cả danh mục)
      query = 'type == \$0 AND date >= \$1 AND date <= \$2';
      args = [
        entity.TransactionType.expense.name,
        budget.startDate,
        budget.endDate,
      ];
    }

    // Nếu có walletId, thêm điều kiện
    if (budget.walletId != null) {
      query += ' AND walletId == \$${args.length}';
      args.add(budget.walletId);
    }

    final transactions = _database.query<TransactionModel>(query, args);

    double total = 0.0;
    for (final t in transactions) {
      total += t.amount;
    }
    return total;
  }

  @override
  Stream<List<Budget>> watchBudgets() {
    return _database.findAll<BudgetModel>().changes.asyncMap((changes) async {
      final budgets = <Budget>[];
      for (final model in changes.results) {
        final spent = await _calculateSpentForBudget(model);
        budgets.add(model.toEntity().copyWith(spent: spent));
      }
      return budgets;
    });
  }
}
