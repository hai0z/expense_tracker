import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/entities/budget.dart';
import '../../../domain/repositories/budget_repository.dart';

part 'budget_event.dart';
part 'budget_state.dart';

class BudgetBloc extends Bloc<BudgetEvent, BudgetState> {
  final BudgetRepository _budgetRepository;

  BudgetBloc({required BudgetRepository budgetRepository})
    : _budgetRepository = budgetRepository,
      super(const BudgetState()) {
    on<LoadBudgets>(_onLoadBudgets);
    on<LoadActiveBudgets>(_onLoadActiveBudgets);
    on<AddBudget>(_onAddBudget);
    on<UpdateBudget>(_onUpdateBudget);
    on<DeleteBudget>(_onDeleteBudget);
  }

  Future<void> _onLoadBudgets(
    LoadBudgets event,
    Emitter<BudgetState> emit,
  ) async {
    emit(state.copyWith(status: BudgetStatus.loading));
    try {
      final budgets = await _budgetRepository.getAllBudgets();
      final activeBudgets = budgets.where((b) => b.isActive).toList();

      emit(
        state.copyWith(
          status: BudgetStatus.success,
          budgets: budgets,
          activeBudgets: activeBudgets,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: BudgetStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onLoadActiveBudgets(
    LoadActiveBudgets event,
    Emitter<BudgetState> emit,
  ) async {
    emit(state.copyWith(status: BudgetStatus.loading));
    try {
      final activeBudgets = await _budgetRepository.getActiveBudgets();
      emit(
        state.copyWith(
          status: BudgetStatus.success,
          activeBudgets: activeBudgets,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: BudgetStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onAddBudget(AddBudget event, Emitter<BudgetState> emit) async {
    try {
      await _budgetRepository.addBudget(event.budget);
      add(LoadBudgets());
    } catch (e) {
      emit(
        state.copyWith(
          status: BudgetStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onUpdateBudget(
    UpdateBudget event,
    Emitter<BudgetState> emit,
  ) async {
    try {
      await _budgetRepository.updateBudget(event.budget);
      add(LoadBudgets());
    } catch (e) {
      emit(
        state.copyWith(
          status: BudgetStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onDeleteBudget(
    DeleteBudget event,
    Emitter<BudgetState> emit,
  ) async {
    try {
      await _budgetRepository.deleteBudget(event.id);
      add(LoadBudgets());
    } catch (e) {
      emit(
        state.copyWith(
          status: BudgetStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}
