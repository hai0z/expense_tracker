import '../../domain/entities/wallet.dart';
import '../../domain/repositories/wallet_repository.dart';
import '../datasources/realm_database.dart';
import '../models/wallet_model.dart';

class WalletRepositoryImpl implements WalletRepository {
  final RealmDatabase _database;

  WalletRepositoryImpl(this._database);

  @override
  Future<List<Wallet>> getAllWallets() async {
    final results = _database.query<WalletModel>(
      'TRUEPREDICATE SORT(order ASC)',
    );
    return results.map((e) => e.toEntity()).toList();
  }

  @override
  Future<Wallet?> getWalletById(String id) async {
    final model = _database.findById<WalletModel>(id);
    return model?.toEntity();
  }

  @override
  Future<Wallet?> getDefaultWallet() async {
    final results = _database.query<WalletModel>('isDefault == true LIMIT(1)');
    return results.isNotEmpty ? results.first.toEntity() : null;
  }

  @override
  Future<void> addWallet(Wallet wallet) async {
    _database.add(wallet.toModel());
  }

  @override
  Future<void> updateWallet(Wallet wallet) async {
    _database.update(wallet.toModel());
  }

  @override
  Future<void> deleteWallet(String id) async {
    _database.deleteById<WalletModel>(id);
  }

  @override
  Future<void> updateBalance(String id, double amount) async {
    final model = _database.findById<WalletModel>(id);
    if (model != null) {
      _database.realm.write(() {
        model.balance += amount;
        model.updatedAt = DateTime.now();
      });
    }
  }

  @override
  Future<double> getTotalBalance() async {
    final results = _database.query<WalletModel>('includeInTotal == true');
    double total = 0.0;
    for (final w in results) {
      total += w.balance;
    }
    return total;
  }

  @override
  Stream<List<Wallet>> watchWallets() {
    return _database.findAll<WalletModel>().changes.map(
      (changes) => changes.results.map((e) => e.toEntity()).toList(),
    );
  }
}
