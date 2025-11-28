import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/entities/savings_goal.dart';
import '../../../domain/repositories/savings_goal_repository.dart';

part 'savings_event.dart';
part 'savings_state.dart';

class SavingsBloc extends Bloc<SavingsEvent, SavingsState> {
  final SavingsGoalRepository _repository;

  SavingsBloc({required SavingsGoalRepository repository})
    : _repository = repository,
      super(const SavingsState()) {
    on<LoadSavingsGoals>(_onLoadSavingsGoals);
    on<AddSavingsGoal>(_onAddSavingsGoal);
    on<UpdateSavingsGoal>(_onUpdateSavingsGoal);
    on<DeleteSavingsGoal>(_onDeleteSavingsGoal);
    on<AddToSavingsGoal>(_onAddToSavingsGoal);
    on<WithdrawFromSavingsGoal>(_onWithdrawFromSavingsGoal);
  }

  Future<void> _onLoadSavingsGoals(
    LoadSavingsGoals event,
    Emitter<SavingsState> emit,
  ) async {
    emit(state.copyWith(status: SavingsStatus.loading));
    try {
      final goals = await _repository.getAllSavingsGoals();
      emit(state.copyWith(status: SavingsStatus.success, goals: goals));
    } catch (e) {
      emit(
        state.copyWith(
          status: SavingsStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onAddSavingsGoal(
    AddSavingsGoal event,
    Emitter<SavingsState> emit,
  ) async {
    try {
      await _repository.addSavingsGoal(event.goal);
      add(LoadSavingsGoals());
    } catch (e) {
      emit(
        state.copyWith(
          status: SavingsStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onUpdateSavingsGoal(
    UpdateSavingsGoal event,
    Emitter<SavingsState> emit,
  ) async {
    try {
      await _repository.updateSavingsGoal(event.goal);
      add(LoadSavingsGoals());
    } catch (e) {
      emit(
        state.copyWith(
          status: SavingsStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onDeleteSavingsGoal(
    DeleteSavingsGoal event,
    Emitter<SavingsState> emit,
  ) async {
    try {
      await _repository.deleteSavingsGoal(event.id);
      add(LoadSavingsGoals());
    } catch (e) {
      emit(
        state.copyWith(
          status: SavingsStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onAddToSavingsGoal(
    AddToSavingsGoal event,
    Emitter<SavingsState> emit,
  ) async {
    try {
      await _repository.addToGoal(event.id, event.amount);
      add(LoadSavingsGoals());
    } catch (e) {
      emit(
        state.copyWith(
          status: SavingsStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onWithdrawFromSavingsGoal(
    WithdrawFromSavingsGoal event,
    Emitter<SavingsState> emit,
  ) async {
    try {
      await _repository.withdrawFromGoal(event.id, event.amount);
      add(LoadSavingsGoals());
    } catch (e) {
      emit(
        state.copyWith(
          status: SavingsStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}
