import '../entities/budget.dart';

abstract class BudgetRepository {
  Future<List<Budget>> getAllBudgets();
  Future<List<Budget>> getActiveBudgets();
  Future<Budget?> getBudgetById(String id);
  Future<List<Budget>> getBudgetsByCategory(String categoryId);
  Future<void> addBudget(Budget budget);
  Future<void> updateBudget(Budget budget);
  Future<void> deleteBudget(String id);
  Future<void> updateSpent(String id, double spent);
  Future<void> recalculateAllBudgets();
  Stream<List<Budget>> watchBudgets();
}
