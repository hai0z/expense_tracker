import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class SavingsGoal extends Equatable {
  final String id;
  final String name;
  final double targetAmount;
  final double currentAmount;
  final String? walletId;
  final DateTime? targetDate;
  final String icon;
  final Color color;
  final bool isCompleted;
  final DateTime createdAt;
  final DateTime updatedAt;

  const SavingsGoal({
    required this.id,
    required this.name,
    required this.targetAmount,
    this.currentAmount = 0,
    this.walletId,
    this.targetDate,
    this.icon = 'savings',
    this.color = Colors.blue,
    this.isCompleted = false,
    required this.createdAt,
    required this.updatedAt,
  });

  double get progress => targetAmount > 0 ? (currentAmount / targetAmount) : 0;
  double get percentComplete => progress * 100;
  double get remaining => targetAmount - currentAmount;
  bool get isAchieved => currentAmount >= targetAmount;

  int? get daysRemaining {
    if (targetDate == null) return null;
    final now = DateTime.now();
    return targetDate!.difference(now).inDays;
  }

  double? get dailySavingsNeeded {
    if (targetDate == null || remaining <= 0) return null;
    final days = daysRemaining;
    if (days == null || days <= 0) return remaining;
    return remaining / days;
  }

  SavingsGoal copyWith({
    String? id,
    String? name,
    double? targetAmount,
    double? currentAmount,
    String? walletId,
    DateTime? targetDate,
    String? icon,
    Color? color,
    bool? isCompleted,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return SavingsGoal(
      id: id ?? this.id,
      name: name ?? this.name,
      targetAmount: targetAmount ?? this.targetAmount,
      currentAmount: currentAmount ?? this.currentAmount,
      walletId: walletId ?? this.walletId,
      targetDate: targetDate ?? this.targetDate,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    targetAmount,
    currentAmount,
    walletId,
    targetDate,
    icon,
    color,
    isCompleted,
    createdAt,
    updatedAt,
  ];
}
