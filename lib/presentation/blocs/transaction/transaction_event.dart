part of 'transaction_bloc.dart';

abstract class TransactionEvent extends Equatable {
  const TransactionEvent();

  @override
  List<Object?> get props => [];
}

class LoadTransactions extends TransactionEvent {
  final DateTime? startDate;
  final DateTime? endDate;

  const LoadTransactions({this.startDate, this.endDate});

  @override
  List<Object?> get props => [startDate, endDate];
}

class LoadTransactionsByCategory extends TransactionEvent {
  final String categoryId;

  const LoadTransactionsByCategory(this.categoryId);

  @override
  List<Object?> get props => [categoryId];
}

class LoadTransactionsByWallet extends TransactionEvent {
  final String walletId;

  const LoadTransactionsByWallet(this.walletId);

  @override
  List<Object?> get props => [walletId];
}

class AddTransaction extends TransactionEvent {
  final Transaction transaction;

  const AddTransaction(this.transaction);

  @override
  List<Object?> get props => [transaction];
}

class UpdateTransaction extends TransactionEvent {
  final Transaction transaction;

  const UpdateTransaction(this.transaction);

  @override
  List<Object?> get props => [transaction];
}

class DeleteTransaction extends TransactionEvent {
  final String id;

  const DeleteTransaction(this.id);

  @override
  List<Object?> get props => [id];
}

class FilterTransactions extends TransactionEvent {
  final TransactionType? type;
  final String? categoryId;
  final DateTime? startDate;
  final DateTime? endDate;

  const FilterTransactions({
    this.type,
    this.categoryId,
    this.startDate,
    this.endDate,
  });

  @override
  List<Object?> get props => [type, categoryId, startDate, endDate];
}

class SearchTransactions extends TransactionEvent {
  final String query;

  const SearchTransactions(this.query);

  @override
  List<Object?> get props => [query];
}
