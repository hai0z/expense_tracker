part of 'budget_bloc.dart';

enum BudgetStatus { initial, loading, success, failure }

class BudgetState extends Equatable {
  final BudgetStatus status;
  final List<Budget> budgets;
  final List<Budget> activeBudgets;
  final String? errorMessage;

  const BudgetState({
    this.status = BudgetStatus.initial,
    this.budgets = const [],
    this.activeBudgets = const [],
    this.errorMessage,
  });

  BudgetState copyWith({
    BudgetStatus? status,
    List<Budget>? budgets,
    List<Budget>? activeBudgets,
    String? errorMessage,
  }) {
    return BudgetState(
      status: status ?? this.status,
      budgets: budgets ?? this.budgets,
      activeBudgets: activeBudgets ?? this.activeBudgets,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, budgets, activeBudgets, errorMessage];
}
