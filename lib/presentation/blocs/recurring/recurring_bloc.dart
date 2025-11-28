import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/entities/recurring_transaction.dart';
import '../../../domain/repositories/recurring_transaction_repository.dart';

// Events
abstract class RecurringEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadRecurringTransactions extends RecurringEvent {}

class AddRecurringTransaction extends RecurringEvent {
  final RecurringTransaction recurring;
  AddRecurringTransaction(this.recurring);
  @override
  List<Object?> get props => [recurring];
}

class UpdateRecurringTransaction extends RecurringEvent {
  final RecurringTransaction recurring;
  UpdateRecurringTransaction(this.recurring);
  @override
  List<Object?> get props => [recurring];
}

class DeleteRecurringTransaction extends RecurringEvent {
  final String id;
  DeleteRecurringTransaction(this.id);
  @override
  List<Object?> get props => [id];
}

class ExecuteRecurringTransaction extends RecurringEvent {
  final String id;
  ExecuteRecurringTransaction(this.id);
  @override
  List<Object?> get props => [id];
}

// State
enum RecurringStatus { initial, loading, loaded, error }

class RecurringState extends Equatable {
  final List<RecurringTransaction> recurringTransactions;
  final List<RecurringTransaction> dueTransactions;
  final RecurringStatus status;
  final String? errorMessage;

  const RecurringState({
    this.recurringTransactions = const [],
    this.dueTransactions = const [],
    this.status = RecurringStatus.initial,
    this.errorMessage,
  });

  RecurringState copyWith({
    List<RecurringTransaction>? recurringTransactions,
    List<RecurringTransaction>? dueTransactions,
    RecurringStatus? status,
    String? errorMessage,
  }) {
    return RecurringState(
      recurringTransactions:
          recurringTransactions ?? this.recurringTransactions,
      dueTransactions: dueTransactions ?? this.dueTransactions,
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    recurringTransactions,
    dueTransactions,
    status,
    errorMessage,
  ];
}

// Bloc
class RecurringBloc extends Bloc<RecurringEvent, RecurringState> {
  final RecurringTransactionRepository _repository;

  RecurringBloc({required RecurringTransactionRepository repository})
    : _repository = repository,
      super(const RecurringState()) {
    on<LoadRecurringTransactions>(_onLoad);
    on<AddRecurringTransaction>(_onAdd);
    on<UpdateRecurringTransaction>(_onUpdate);
    on<DeleteRecurringTransaction>(_onDelete);
    on<ExecuteRecurringTransaction>(_onExecute);
  }

  Future<void> _onLoad(
    LoadRecurringTransactions event,
    Emitter<RecurringState> emit,
  ) async {
    emit(state.copyWith(status: RecurringStatus.loading));
    try {
      final all = await _repository.getAllRecurringTransactions();
      final due = await _repository.getDueRecurringTransactions();
      emit(
        state.copyWith(
          recurringTransactions: all,
          dueTransactions: due,
          status: RecurringStatus.loaded,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: RecurringStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onAdd(
    AddRecurringTransaction event,
    Emitter<RecurringState> emit,
  ) async {
    await _repository.addRecurringTransaction(event.recurring);
    add(LoadRecurringTransactions());
  }

  Future<void> _onUpdate(
    UpdateRecurringTransaction event,
    Emitter<RecurringState> emit,
  ) async {
    await _repository.updateRecurringTransaction(event.recurring);
    add(LoadRecurringTransactions());
  }

  Future<void> _onDelete(
    DeleteRecurringTransaction event,
    Emitter<RecurringState> emit,
  ) async {
    await _repository.deleteRecurringTransaction(event.id);
    add(LoadRecurringTransactions());
  }

  Future<void> _onExecute(
    ExecuteRecurringTransaction event,
    Emitter<RecurringState> emit,
  ) async {
    await _repository.markAsExecuted(event.id, DateTime.now());
    add(LoadRecurringTransactions());
  }
}
