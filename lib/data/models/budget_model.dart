import 'package:realm/realm.dart';
import '../../domain/entities/budget.dart';

part 'budget_model.realm.dart';

@RealmModel()
class _BudgetModel {
  @PrimaryKey()
  late String id;
  late String name;
  late double amount;
  late double spent;
  late String? categoryId;
  late String? walletId;
  late String period; // daily, weekly, monthly, yearly, custom
  late DateTime startDate;
  late DateTime endDate;
  late bool isActive;
  late bool notifyOnExceed;
  late double notifyAtPercent;
  late DateTime createdAt;
  late DateTime updatedAt;
}

extension BudgetModelMapper on BudgetModel {
  Budget toEntity() {
    return Budget(
      id: id,
      name: name,
      amount: amount,
      spent: spent,
      categoryId: categoryId,
      walletId: walletId,
      period: BudgetPeriod.values.firstWhere(
        (e) => e.name == period,
        orElse: () => BudgetPeriod.monthly,
      ),
      startDate: startDate,
      endDate: endDate,
      isActive: isActive,
      notifyOnExceed: notifyOnExceed,
      notifyAtPercent: notifyAtPercent,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

extension BudgetEntityMapper on Budget {
  BudgetModel toModel() {
    return BudgetModel(
      id,
      name,
      amount,
      spent,
      period.name,
      startDate,
      endDate,
      isActive,
      notifyOnExceed,
      notifyAtPercent,
      createdAt,
      updatedAt,
      categoryId: categoryId,
      walletId: walletId,
    );
  }
}
