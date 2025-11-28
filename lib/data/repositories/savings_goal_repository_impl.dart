import '../datasources/realm_database.dart';
import '../models/savings_goal_model.dart';
import '../../domain/entities/savings_goal.dart';
import '../../domain/repositories/savings_goal_repository.dart';

class SavingsGoalRepositoryImpl implements SavingsGoalRepository {
  final RealmDatabase _database;

  SavingsGoalRepositoryImpl(this._database);

  @override
  Future<List<SavingsGoal>> getAllSavingsGoals() async {
    final models = _database.findAll<SavingsGoalModel>();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<SavingsGoal>> getActiveSavingsGoals() async {
    final models = _database.query<SavingsGoalModel>('isCompleted == false');
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<SavingsGoal?> getSavingsGoalById(String id) async {
    final model = _database.findById<SavingsGoalModel>(id);
    return model?.toEntity();
  }

  @override
  Future<void> addSavingsGoal(SavingsGoal goal) async {
    _database.add(goal.toModel());
  }

  @override
  Future<void> updateSavingsGoal(SavingsGoal goal) async {
    _database.update(goal.toModel());
  }

  @override
  Future<void> deleteSavingsGoal(String id) async {
    _database.deleteById<SavingsGoalModel>(id);
  }

  @override
  Future<void> addToGoal(String id, double amount) async {
    final model = _database.findById<SavingsGoalModel>(id);
    if (model != null) {
      final updated = model.toEntity().copyWith(
        currentAmount: model.currentAmount + amount,
        isCompleted: (model.currentAmount + amount) >= model.targetAmount,
        updatedAt: DateTime.now(),
      );
      _database.update(updated.toModel());
    }
  }

  @override
  Future<void> withdrawFromGoal(String id, double amount) async {
    final model = _database.findById<SavingsGoalModel>(id);
    if (model != null) {
      final newAmount = (model.currentAmount - amount).clamp(
        0.0,
        double.infinity,
      );
      final updated = model.toEntity().copyWith(
        currentAmount: newAmount,
        isCompleted: false,
        updatedAt: DateTime.now(),
      );
      _database.update(updated.toModel());
    }
  }
}
