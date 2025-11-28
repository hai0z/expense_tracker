import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/entities/savings_goal.dart';
import '../../../domain/repositories/savings_goal_repository.dart';

// Events
abstract class SavingsEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadSavingsGoals extends SavingsEvent {}

class AddSavingsGoal extends SavingsEvent {
  final SavingsGoal goal;
  AddSavingsGoal(this.goal);
  @override
  List<Object?> get props => [goal];
}

class UpdateSavingsGoal extends SavingsEvent {
  final SavingsGoal goal;
  UpdateSavingsGoal(this.goal);
  @override
  List<Object?> get props => [goal];
}

class DeleteSavingsGoal extends SavingsEvent {
  final String id;
  DeleteSavingsGoal(this.id);
  @override
  List<Object?> get props => [id];
}

class AddToSavingsGoal extends SavingsEvent {
  final String id;
  final double amount;
  AddToSavingsGoal(this.id, this.amount);
  @override
  List<Object?> get props => [id, amount];
}

class WithdrawFromSavingsGoal extends SavingsEvent {
  final String id;
  final double amount;
  WithdrawFromSavingsGoal(this.id, this.amount);
  @override
  List<Object?> get props => [id, amount];
}

// State
enum SavingsStatus { initial, loading, loaded, error }

class SavingsState extends Equatable {
  final List<SavingsGoal> goals;
  final List<SavingsGoal> activeGoals;
  final List<SavingsGoal> completedGoals;
  final SavingsStatus status;
  final String? errorMessage;

  const SavingsState({
    this.goals = const [],
    this.activeGoals = const [],
    this.completedGoals = const [],
    this.status = SavingsStatus.initial,
    this.errorMessage,
  });

  double get totalSaved => goals.fold(0, (sum, g) => sum + g.currentAmount);
  double get totalTarget => goals.fold(0, (sum, g) => sum + g.targetAmount);

  SavingsState copyWith({
    List<SavingsGoal>? goals,
    List<SavingsGoal>? activeGoals,
    List<SavingsGoal>? completedGoals,
    SavingsStatus? status,
    String? errorMessage,
  }) {
    return SavingsState(
      goals: goals ?? this.goals,
      activeGoals: activeGoals ?? this.activeGoals,
      completedGoals: completedGoals ?? this.completedGoals,
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    goals,
    activeGoals,
    completedGoals,
    status,
    errorMessage,
  ];
}

// Bloc
class SavingsBloc extends Bloc<SavingsEvent, SavingsState> {
  final SavingsGoalRepository _repository;

  SavingsBloc({required SavingsGoalRepository repository})
    : _repository = repository,
      super(const SavingsState()) {
    on<LoadSavingsGoals>(_onLoad);
    on<AddSavingsGoal>(_onAdd);
    on<UpdateSavingsGoal>(_onUpdate);
    on<DeleteSavingsGoal>(_onDelete);
    on<AddToSavingsGoal>(_onAddTo);
    on<WithdrawFromSavingsGoal>(_onWithdraw);
  }

  Future<void> _onLoad(
    LoadSavingsGoals event,
    Emitter<SavingsState> emit,
  ) async {
    emit(state.copyWith(status: SavingsStatus.loading));
    try {
      final all = await _repository.getAllSavingsGoals();
      final active = all.where((g) => !g.isCompleted).toList();
      final completed = all.where((g) => g.isCompleted).toList();
      emit(
        state.copyWith(
          goals: all,
          activeGoals: active,
          completedGoals: completed,
          status: SavingsStatus.loaded,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(status: SavingsStatus.error, errorMessage: e.toString()),
      );
    }
  }

  Future<void> _onAdd(AddSavingsGoal event, Emitter<SavingsState> emit) async {
    await _repository.addSavingsGoal(event.goal);
    add(LoadSavingsGoals());
  }

  Future<void> _onUpdate(
    UpdateSavingsGoal event,
    Emitter<SavingsState> emit,
  ) async {
    await _repository.updateSavingsGoal(event.goal);
    add(LoadSavingsGoals());
  }

  Future<void> _onDelete(
    DeleteSavingsGoal event,
    Emitter<SavingsState> emit,
  ) async {
    await _repository.deleteSavingsGoal(event.id);
    add(LoadSavingsGoals());
  }

  Future<void> _onAddTo(
    AddToSavingsGoal event,
    Emitter<SavingsState> emit,
  ) async {
    await _repository.addToGoal(event.id, event.amount);
    add(LoadSavingsGoals());
  }

  Future<void> _onWithdraw(
    WithdrawFromSavingsGoal event,
    Emitter<SavingsState> emit,
  ) async {
    await _repository.withdrawFromGoal(event.id, event.amount);
    add(LoadSavingsGoals());
  }
}
