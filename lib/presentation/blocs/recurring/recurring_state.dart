part of 'recurring_bloc.dart';

enum RecurringStatus { initial, loading, success, failure }

class RecurringState extends Equatable {
  final RecurringStatus status;
  final List<RecurringTransaction> transactions;
  final String? errorMessage;

  const RecurringState({
    this.status = RecurringStatus.initial,
    this.transactions = const [],
    this.errorMessage,
  });

  RecurringState copyWith({
    RecurringStatus? status,
    List<RecurringTransaction>? transactions,
    String? errorMessage,
  }) {
    return RecurringState(
      status: status ?? this.status,
      transactions: transactions ?? this.transactions,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, transactions, errorMessage];
}
