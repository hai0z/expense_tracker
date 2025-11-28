part of 'savings_bloc.dart';

abstract class SavingsEvent extends Equatable {
  const SavingsEvent();

  @override
  List<Object?> get props => [];
}

class LoadSavingsGoals extends SavingsEvent {}

class AddSavingsGoal extends SavingsEvent {
  final SavingsGoal goal;

  const AddSavingsGoal(this.goal);

  @override
  List<Object?> get props => [goal];
}

class UpdateSavingsGoal extends SavingsEvent {
  final SavingsGoal goal;

  const UpdateSavingsGoal(this.goal);

  @override
  List<Object?> get props => [goal];
}

class DeleteSavingsGoal extends SavingsEvent {
  final String id;

  const DeleteSavingsGoal(this.id);

  @override
  List<Object?> get props => [id];
}

class AddToSavingsGoal extends SavingsEvent {
  final String id;
  final double amount;

  const AddToSavingsGoal(this.id, this.amount);

  @override
  List<Object?> get props => [id, amount];
}

class WithdrawFromSavingsGoal extends SavingsEvent {
  final String id;
  final double amount;

  const WithdrawFromSavingsGoal(this.id, this.amount);

  @override
  List<Object?> get props => [id, amount];
}
