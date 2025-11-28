import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/entities/transaction.dart';
import '../../../domain/repositories/transaction_repository.dart';
import '../../../domain/repositories/wallet_repository.dart';
import '../../../domain/repositories/budget_repository.dart';

part 'transaction_event.dart';
part 'transaction_state.dart';

class TransactionBloc extends Bloc<TransactionEvent, TransactionState> {
  final TransactionRepository _transactionRepository;
  final WalletRepository _walletRepository;
  final BudgetRepository _budgetRepository;

  TransactionBloc({
    required TransactionRepository transactionRepository,
    required WalletRepository walletRepository,
    required BudgetRepository budgetRepository,
  }) : _transactionRepository = transactionRepository,
       _walletRepository = walletRepository,
       _budgetRepository = budgetRepository,
       super(const TransactionState()) {
    on<LoadTransactions>(_onLoadTransactions);
    on<LoadTransactionsByCategory>(_onLoadTransactionsByCategory);
    on<LoadTransactionsByWallet>(_onLoadTransactionsByWallet);
    on<AddTransaction>(_onAddTransaction);
    on<UpdateTransaction>(_onUpdateTransaction);
    on<DeleteTransaction>(_onDeleteTransaction);
    on<FilterTransactions>(_onFilterTransactions);
    on<SearchTransactions>(_onSearchTransactions);
  }

  Future<void> _onLoadTransactions(
    LoadTransactions event,
    Emitter<TransactionState> emit,
  ) async {
    emit(state.copyWith(status: TransactionStatus.loading));
    try {
      final now = DateTime.now();
      final startDate = event.startDate ?? DateTime(now.year, now.month, 1);
      final endDate =
          event.endDate ?? DateTime(now.year, now.month + 1, 0, 23, 59, 59);

      final transactions = await _transactionRepository
          .getTransactionsByDateRange(startDate, endDate);
      final totalIncome = await _transactionRepository.getTotalByType(
        TransactionType.income,
        startDate,
        endDate,
      );
      final totalExpense = await _transactionRepository.getTotalByType(
        TransactionType.expense,
        startDate,
        endDate,
      );

      emit(
        state.copyWith(
          status: TransactionStatus.success,
          transactions: transactions,
          filteredTransactions: transactions,
          totalIncome: totalIncome,
          totalExpense: totalExpense,
          startDate: startDate,
          endDate: endDate,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: TransactionStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onLoadTransactionsByCategory(
    LoadTransactionsByCategory event,
    Emitter<TransactionState> emit,
  ) async {
    emit(state.copyWith(status: TransactionStatus.loading));
    try {
      final transactions = await _transactionRepository
          .getTransactionsByCategory(event.categoryId);
      emit(
        state.copyWith(
          status: TransactionStatus.success,
          transactions: transactions,
          filteredTransactions: transactions,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: TransactionStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onLoadTransactionsByWallet(
    LoadTransactionsByWallet event,
    Emitter<TransactionState> emit,
  ) async {
    emit(state.copyWith(status: TransactionStatus.loading));
    try {
      final transactions = await _transactionRepository.getTransactionsByWallet(
        event.walletId,
      );
      emit(
        state.copyWith(
          status: TransactionStatus.success,
          transactions: transactions,
          filteredTransactions: transactions,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: TransactionStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onAddTransaction(
    AddTransaction event,
    Emitter<TransactionState> emit,
  ) async {
    try {
      await _transactionRepository.addTransaction(event.transaction);

      // Update wallet balance
      if (event.transaction.type == TransactionType.income) {
        await _walletRepository.updateBalance(
          event.transaction.walletId,
          event.transaction.amount,
        );
      } else if (event.transaction.type == TransactionType.expense) {
        await _walletRepository.updateBalance(
          event.transaction.walletId,
          -event.transaction.amount,
        );
      } else if (event.transaction.type == TransactionType.transfer &&
          event.transaction.toWalletId != null) {
        await _walletRepository.updateBalance(
          event.transaction.walletId,
          -event.transaction.amount,
        );
        await _walletRepository.updateBalance(
          event.transaction.toWalletId!,
          event.transaction.amount,
        );
      }

      // Recalculate budgets khi có giao dịch chi tiêu mới
      if (event.transaction.type == TransactionType.expense) {
        await _budgetRepository.recalculateAllBudgets();
      }

      // Emit trạng thái added để các bloc khác có thể react
      emit(state.copyWith(status: TransactionStatus.added));

      add(LoadTransactions(startDate: state.startDate, endDate: state.endDate));
    } catch (e) {
      emit(
        state.copyWith(
          status: TransactionStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onUpdateTransaction(
    UpdateTransaction event,
    Emitter<TransactionState> emit,
  ) async {
    try {
      // Get old transaction to revert balance
      final oldTransaction = await _transactionRepository.getTransactionById(
        event.transaction.id,
      );
      if (oldTransaction != null) {
        // Revert old balance
        if (oldTransaction.type == TransactionType.income) {
          await _walletRepository.updateBalance(
            oldTransaction.walletId,
            -oldTransaction.amount,
          );
        } else if (oldTransaction.type == TransactionType.expense) {
          await _walletRepository.updateBalance(
            oldTransaction.walletId,
            oldTransaction.amount,
          );
        }
      }

      await _transactionRepository.updateTransaction(event.transaction);

      // Apply new balance
      if (event.transaction.type == TransactionType.income) {
        await _walletRepository.updateBalance(
          event.transaction.walletId,
          event.transaction.amount,
        );
      } else if (event.transaction.type == TransactionType.expense) {
        await _walletRepository.updateBalance(
          event.transaction.walletId,
          -event.transaction.amount,
        );
      }

      // Recalculate budgets
      await _budgetRepository.recalculateAllBudgets();

      add(LoadTransactions(startDate: state.startDate, endDate: state.endDate));
    } catch (e) {
      emit(
        state.copyWith(
          status: TransactionStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onDeleteTransaction(
    DeleteTransaction event,
    Emitter<TransactionState> emit,
  ) async {
    try {
      final transaction = await _transactionRepository.getTransactionById(
        event.id,
      );
      if (transaction != null) {
        // Revert balance
        if (transaction.type == TransactionType.income) {
          await _walletRepository.updateBalance(
            transaction.walletId,
            -transaction.amount,
          );
        } else if (transaction.type == TransactionType.expense) {
          await _walletRepository.updateBalance(
            transaction.walletId,
            transaction.amount,
          );
        }
      }

      await _transactionRepository.deleteTransaction(event.id);

      // Recalculate budgets
      await _budgetRepository.recalculateAllBudgets();

      add(LoadTransactions(startDate: state.startDate, endDate: state.endDate));
    } catch (e) {
      emit(
        state.copyWith(
          status: TransactionStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  void _onFilterTransactions(
    FilterTransactions event,
    Emitter<TransactionState> emit,
  ) {
    var filtered = state.transactions;

    if (event.type != null) {
      filtered = filtered.where((t) => t.type == event.type).toList();
    }

    if (event.categoryId != null) {
      filtered = filtered
          .where((t) => t.categoryId == event.categoryId)
          .toList();
    }

    emit(
      state.copyWith(
        filteredTransactions: filtered,
        filterType: event.type,
        filterCategoryId: event.categoryId,
      ),
    );
  }

  void _onSearchTransactions(
    SearchTransactions event,
    Emitter<TransactionState> emit,
  ) {
    if (event.query.isEmpty) {
      emit(state.copyWith(filteredTransactions: state.transactions));
      return;
    }

    final query = event.query.toLowerCase();
    final filtered = state.transactions.where((t) {
      return t.note?.toLowerCase().contains(query) ?? false;
    }).toList();

    emit(state.copyWith(filteredTransactions: filtered));
  }
}
