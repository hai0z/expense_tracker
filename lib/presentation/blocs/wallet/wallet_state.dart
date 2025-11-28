part of 'wallet_bloc.dart';

enum WalletStatus { initial, loading, success, failure }

class WalletState extends Equatable {
  final WalletStatus status;
  final List<Wallet> wallets;
  final Wallet? selectedWallet;
  final double totalBalance;
  final String? errorMessage;

  const WalletState({
    this.status = WalletStatus.initial,
    this.wallets = const [],
    this.selectedWallet,
    this.totalBalance = 0,
    this.errorMessage,
  });

  WalletState copyWith({
    WalletStatus? status,
    List<Wallet>? wallets,
    Wallet? selectedWallet,
    double? totalBalance,
    String? errorMessage,
  }) {
    return WalletState(
      status: status ?? this.status,
      wallets: wallets ?? this.wallets,
      selectedWallet: selectedWallet ?? this.selectedWallet,
      totalBalance: totalBalance ?? this.totalBalance,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    wallets,
    selectedWallet,
    totalBalance,
    errorMessage,
  ];
}
