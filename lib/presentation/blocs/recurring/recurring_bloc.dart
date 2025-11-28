import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';
import '../../../domain/entities/recurring_transaction.dart';
import '../../../domain/entities/transaction.dart';
import '../../../domain/repositories/recurring_transaction_repository.dart';
import '../../../domain/repositories/transaction_repository.dart';
import '../../../domain/repositories/wallet_repository.dart';
import '../../../domain/repositories/budget_repository.dart';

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

class AutoExecuteDueTransactions extends RecurringEvent {}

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
  final TransactionRepository _transactionRepository;
  final WalletRepository _walletRepository;
  final BudgetRepository _budgetRepository;

  RecurringBloc({
    required RecurringTransactionRepository repository,
    required TransactionRepository transactionRepository,
    required WalletRepository walletRepository,
    required BudgetRepository budgetRepository,
  }) : _repository = repository,
       _transactionRepository = transactionRepository,
       _walletRepository = walletRepository,
       _budgetRepository = budgetRepository,
       super(const RecurringState()) {
    on<LoadRecurringTransactions>(_onLoad);
    on<AddRecurringTransaction>(_onAdd);
    on<UpdateRecurringTransaction>(_onUpdate);
    on<DeleteRecurringTransaction>(_onDelete);
    on<ExecuteRecurringTransaction>(_onExecute);
    on<AutoExecuteDueTransactions>(_onAutoExecute);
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
    try {
      // Lấy thông tin giao dịch định kỳ
      final recurring = await _repository.getRecurringTransactionById(event.id);
      if (recurring == null) return;

      final now = DateTime.now();

      // Tạo giao dịch thật
      final transaction = Transaction(
        id: const Uuid().v4(),
        amount: recurring.amount,
        type: recurring.type,
        categoryId: recurring.categoryId,
        walletId: recurring.walletId,
        toWalletId: recurring.toWalletId,
        date: now,
        note: '${recurring.name} (Tự động)',
        createdAt: now,
        updatedAt: now,
      );

      // Lưu giao dịch
      await _transactionRepository.addTransaction(transaction);

      // Cập nhật số dư ví
      final wallet = await _walletRepository.getWalletById(recurring.walletId);
      if (wallet != null) {
        double newBalance = wallet.balance;
        if (recurring.type == TransactionType.income) {
          newBalance += recurring.amount;
        } else if (recurring.type == TransactionType.expense) {
          newBalance -= recurring.amount;
        } else if (recurring.type == TransactionType.transfer &&
            recurring.toWalletId != null) {
          // Trừ từ ví nguồn
          newBalance -= recurring.amount;
          // Cộng vào ví đích
          final toWallet = await _walletRepository.getWalletById(
            recurring.toWalletId!,
          );
          if (toWallet != null) {
            await _walletRepository.updateWallet(
              toWallet.copyWith(
                balance: toWallet.balance + recurring.amount,
                updatedAt: now,
              ),
            );
          }
        }
        await _walletRepository.updateWallet(
          wallet.copyWith(balance: newBalance, updatedAt: now),
        );
      }

      // Cập nhật ngân sách nếu là chi tiêu
      if (recurring.type == TransactionType.expense) {
        await _budgetRepository.recalculateAllBudgets();
      }

      // Đánh dấu đã thực hiện và tính ngày tiếp theo
      await _repository.markAsExecuted(event.id, now);

      add(LoadRecurringTransactions());
    } catch (e) {
      emit(
        state.copyWith(
          status: RecurringStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onAutoExecute(
    AutoExecuteDueTransactions event,
    Emitter<RecurringState> emit,
  ) async {
    try {
      // Lấy tất cả giao dịch quá hạn
      final dueTransactions = await _repository.getDueRecurringTransactions();

      int executedCount = 0;
      for (final recurring in dueTransactions) {
        // Chỉ tự động thực hiện nếu quá hạn (không phải hôm nay)
        // Giao dịch hôm nay để user tự quyết định
        if (recurring.isOverdue) {
          await _executeTransaction(recurring);
          executedCount++;
        }
      }

      if (executedCount > 0) {
        await _budgetRepository.recalculateAllBudgets();
      }

      add(LoadRecurringTransactions());
    } catch (e) {
      emit(
        state.copyWith(
          status: RecurringStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _executeTransaction(RecurringTransaction recurring) async {
    final now = DateTime.now();

    // Tạo giao dịch thật
    final transaction = Transaction(
      id: const Uuid().v4(),
      amount: recurring.amount,
      type: recurring.type,
      categoryId: recurring.categoryId,
      walletId: recurring.walletId,
      toWalletId: recurring.toWalletId,
      date: recurring
          .nextExecuteDate, // Dùng ngày đến hạn, không phải ngày hiện tại
      note: '${recurring.name} (Tự động)',
      createdAt: now,
      updatedAt: now,
    );

    // Lưu giao dịch
    await _transactionRepository.addTransaction(transaction);

    // Cập nhật số dư ví
    final wallet = await _walletRepository.getWalletById(recurring.walletId);
    if (wallet != null) {
      double newBalance = wallet.balance;
      if (recurring.type == TransactionType.income) {
        newBalance += recurring.amount;
      } else if (recurring.type == TransactionType.expense) {
        newBalance -= recurring.amount;
      } else if (recurring.type == TransactionType.transfer &&
          recurring.toWalletId != null) {
        newBalance -= recurring.amount;
        final toWallet = await _walletRepository.getWalletById(
          recurring.toWalletId!,
        );
        if (toWallet != null) {
          await _walletRepository.updateWallet(
            toWallet.copyWith(
              balance: toWallet.balance + recurring.amount,
              updatedAt: now,
            ),
          );
        }
      }
      await _walletRepository.updateWallet(
        wallet.copyWith(balance: newBalance, updatedAt: now),
      );
    }

    // Đánh dấu đã thực hiện
    await _repository.markAsExecuted(recurring.id, now);
  }
}
