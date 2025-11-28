import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/entities/recurring_transaction.dart';
import '../../../domain/entities/transaction.dart';
import '../../../domain/repositories/recurring_transaction_repository.dart';
import '../../../domain/repositories/transaction_repository.dart';
import '../../../domain/repositories/wallet_repository.dart';
import 'package:uuid/uuid.dart';

part 'recurring_event.dart';
part 'recurring_state.dart';

class RecurringBloc extends Bloc<RecurringEvent, RecurringState> {
  final RecurringTransactionRepository _recurringRepository;
  final TransactionRepository _transactionRepository;
  final WalletRepository _walletRepository;

  RecurringBloc({
    required RecurringTransactionRepository recurringRepository,
    required TransactionRepository transactionRepository,
    required WalletRepository walletRepository,
  }) : _recurringRepository = recurringRepository,
       _transactionRepository = transactionRepository,
       _walletRepository = walletRepository,
       super(const RecurringState()) {
    on<LoadRecurringTransactions>(_onLoadRecurringTransactions);
    on<AddRecurringTransaction>(_onAddRecurringTransaction);
    on<UpdateRecurringTransaction>(_onUpdateRecurringTransaction);
    on<DeleteRecurringTransaction>(_onDeleteRecurringTransaction);
    on<ToggleRecurringTransaction>(_onToggleRecurringTransaction);
    on<ExecuteDueTransactions>(_onExecuteDueTransactions);
  }

  Future<void> _onLoadRecurringTransactions(
    LoadRecurringTransactions event,
    Emitter<RecurringState> emit,
  ) async {
    emit(state.copyWith(status: RecurringStatus.loading));
    try {
      final transactions = await _recurringRepository
          .getAllRecurringTransactions();
      emit(
        state.copyWith(
          status: RecurringStatus.success,
          transactions: transactions,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: RecurringStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onAddRecurringTransaction(
    AddRecurringTransaction event,
    Emitter<RecurringState> emit,
  ) async {
    try {
      await _recurringRepository.addRecurringTransaction(event.transaction);
      add(LoadRecurringTransactions());
    } catch (e) {
      emit(
        state.copyWith(
          status: RecurringStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onUpdateRecurringTransaction(
    UpdateRecurringTransaction event,
    Emitter<RecurringState> emit,
  ) async {
    try {
      await _recurringRepository.updateRecurringTransaction(event.transaction);
      add(LoadRecurringTransactions());
    } catch (e) {
      emit(
        state.copyWith(
          status: RecurringStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onDeleteRecurringTransaction(
    DeleteRecurringTransaction event,
    Emitter<RecurringState> emit,
  ) async {
    try {
      await _recurringRepository.deleteRecurringTransaction(event.id);
      add(LoadRecurringTransactions());
    } catch (e) {
      emit(
        state.copyWith(
          status: RecurringStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onToggleRecurringTransaction(
    ToggleRecurringTransaction event,
    Emitter<RecurringState> emit,
  ) async {
    try {
      final transaction = await _recurringRepository
          .getRecurringTransactionById(event.id);
      if (transaction != null) {
        final updated = transaction.copyWith(isActive: event.isActive);
        await _recurringRepository.updateRecurringTransaction(updated);
        add(LoadRecurringTransactions());
      }
    } catch (e) {
      emit(
        state.copyWith(
          status: RecurringStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onExecuteDueTransactions(
    ExecuteDueTransactions event,
    Emitter<RecurringState> emit,
  ) async {
    try {
      final dueTransactions = await _recurringRepository
          .getDueRecurringTransactions();
      final now = DateTime.now();
      const uuid = Uuid();

      for (final recurring in dueTransactions) {
        // Tạo giao dịch thực tế
        final transaction = Transaction(
          id: uuid.v4(),
          amount: recurring.amount,
          type: recurring.type,
          categoryId: recurring.categoryId,
          walletId: recurring.walletId,
          date: now,
          note: '${recurring.note ?? ""} (Tự động)',
          createdAt: now,
          updatedAt: now,
        );

        await _transactionRepository.addTransaction(transaction);

        // Cập nhật số dư ví
        if (recurring.type == TransactionType.income) {
          await _walletRepository.updateBalance(
            recurring.walletId,
            recurring.amount,
          );
        } else {
          await _walletRepository.updateBalance(
            recurring.walletId,
            -recurring.amount,
          );
        }

        // Đánh dấu đã thực hiện
        await _recurringRepository.markAsExecuted(recurring.id, now);
      }

      add(LoadRecurringTransactions());
    } catch (e) {
      emit(
        state.copyWith(
          status: RecurringStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}
