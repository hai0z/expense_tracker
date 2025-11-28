part of 'transaction_bloc.dart';

enum TransactionStatus { initial, loading, success, added, failure }

class TransactionState extends Equatable {
  final TransactionStatus status;
  final List<Transaction> transactions;
  final List<Transaction> filteredTransactions;
  final double totalIncome;
  final double totalExpense;
  final String? errorMessage;
  final DateTime? startDate;
  final DateTime? endDate;
  final TransactionType? filterType;
  final String? filterCategoryId;

  const TransactionState({
    this.status = TransactionStatus.initial,
    this.transactions = const [],
    this.filteredTransactions = const [],
    this.totalIncome = 0,
    this.totalExpense = 0,
    this.errorMessage,
    this.startDate,
    this.endDate,
    this.filterType,
    this.filterCategoryId,
  });

  double get balance => totalIncome - totalExpense;

  TransactionState copyWith({
    TransactionStatus? status,
    List<Transaction>? transactions,
    List<Transaction>? filteredTransactions,
    double? totalIncome,
    double? totalExpense,
    String? errorMessage,
    DateTime? startDate,
    DateTime? endDate,
    TransactionType? filterType,
    String? filterCategoryId,
  }) {
    return TransactionState(
      status: status ?? this.status,
      transactions: transactions ?? this.transactions,
      filteredTransactions: filteredTransactions ?? this.filteredTransactions,
      totalIncome: totalIncome ?? this.totalIncome,
      totalExpense: totalExpense ?? this.totalExpense,
      errorMessage: errorMessage ?? this.errorMessage,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      filterType: filterType ?? this.filterType,
      filterCategoryId: filterCategoryId ?? this.filterCategoryId,
    );
  }

  @override
  List<Object?> get props => [
    status,
    transactions,
    filteredTransactions,
    totalIncome,
    totalExpense,
    errorMessage,
    startDate,
    endDate,
    filterType,
    filterCategoryId,
  ];
}
