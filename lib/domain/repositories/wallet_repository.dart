import '../entities/wallet.dart';

abstract class WalletRepository {
  Future<List<Wallet>> getAllWallets();
  Future<Wallet?> getWalletById(String id);
  Future<Wallet?> getDefaultWallet();
  Future<void> addWallet(Wallet wallet);
  Future<void> updateWallet(Wallet wallet);
  Future<void> deleteWallet(String id);
  Future<void> updateBalance(String id, double amount);
  Future<double> getTotalBalance();
  Stream<List<Wallet>> watchWallets();
}
