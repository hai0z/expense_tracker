import 'package:flutter/material.dart';
import 'package:realm/realm.dart';
import '../../domain/entities/savings_goal.dart';

part 'savings_goal_model.realm.dart';

@RealmModel()
class _SavingsGoalModel {
  @PrimaryKey()
  late String id;
  late String name;
  late double targetAmount;
  late double currentAmount;
  late String? walletId;
  late DateTime? targetDate;
  late String icon;
  late int colorValue;
  late bool isCompleted;
  late DateTime createdAt;
  late DateTime updatedAt;
}

extension SavingsGoalModelMapper on SavingsGoalModel {
  SavingsGoal toEntity() {
    return SavingsGoal(
      id: id,
      name: name,
      targetAmount: targetAmount,
      currentAmount: currentAmount,
      walletId: walletId,
      targetDate: targetDate,
      icon: icon,
      color: Color(colorValue),
      isCompleted: isCompleted,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

extension SavingsGoalEntityMapper on SavingsGoal {
  SavingsGoalModel toModel() {
    return SavingsGoalModel(
      id,
      name,
      targetAmount,
      currentAmount,
      icon,
      color.toARGB32(),
      isCompleted,
      createdAt,
      updatedAt,
      walletId: walletId,
      targetDate: targetDate,
    );
  }
}
