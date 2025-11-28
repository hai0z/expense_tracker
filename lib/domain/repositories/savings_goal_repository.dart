import '../entities/savings_goal.dart';

abstract class SavingsGoalRepository {
  Future<List<SavingsGoal>> getAllSavingsGoals();
  Future<List<SavingsGoal>> getActiveSavingsGoals();
  Future<SavingsGoal?> getSavingsGoalById(String id);
  Future<void> addSavingsGoal(SavingsGoal goal);
  Future<void> updateSavingsGoal(SavingsGoal goal);
  Future<void> deleteSavingsGoal(String id);
  Future<void> addToGoal(String id, double amount);
  Future<void> withdrawFromGoal(String id, double amount);
}
