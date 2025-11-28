part of 'savings_bloc.dart';

enum SavingsStatus { initial, loading, success, failure }

class SavingsState extends Equatable {
  final SavingsStatus status;
  final List<SavingsGoal> goals;
  final String? errorMessage;

  const SavingsState({
    this.status = SavingsStatus.initial,
    this.goals = const [],
    this.errorMessage,
  });

  double get totalSaved => goals.fold(0.0, (sum, g) => sum + g.currentAmount);
  double get totalTarget => goals.fold(0.0, (sum, g) => sum + g.targetAmount);

  SavingsState copyWith({
    SavingsStatus? status,
    List<SavingsGoal>? goals,
    String? errorMessage,
  }) {
    return SavingsState(
      status: status ?? this.status,
      goals: goals ?? this.goals,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, goals, errorMessage];
}
