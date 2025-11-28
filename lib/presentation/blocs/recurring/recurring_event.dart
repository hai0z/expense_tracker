part of 'recurring_bloc.dart';

abstract class RecurringEvent extends Equatable {
  const RecurringEvent();

  @override
  List<Object?> get props => [];
}

class LoadRecurringTransactions extends RecurringEvent {}

class AddRecurringTransaction extends RecurringEvent {
  final RecurringTransaction transaction;

  const AddRecurringTransaction(this.transaction);

  @override
  List<Object?> get props => [transaction];
}

class UpdateRecurringTransaction extends RecurringEvent {
  final RecurringTransaction transaction;

  const UpdateRecurringTransaction(this.transaction);

  @override
  List<Object?> get props => [transaction];
}

class DeleteRecurringTransaction extends RecurringEvent {
  final String id;

  const DeleteRecurringTransaction(this.id);

  @override
  List<Object?> get props => [id];
}

class ToggleRecurringTransaction extends RecurringEvent {
  final String id;
  final bool isActive;

  const ToggleRecurringTransaction(this.id, this.isActive);

  @override
  List<Object?> get props => [id, isActive];
}

class ExecuteDueTransactions extends RecurringEvent {}
