import 'package:realm/realm.dart';
import '../models/transaction_model.dart';
import '../models/category_model.dart';
import '../models/wallet_model.dart';
import '../models/budget_model.dart';
import '../models/recurring_transaction_model.dart';
import '../models/savings_goal_model.dart';

class RealmDatabase {
  static RealmDatabase? _instance;
  late Realm _realm;

  RealmDatabase._();

  static RealmDatabase get instance {
    _instance ??= RealmDatabase._();
    return _instance!;
  }

  Realm get realm => _realm;

  Future<void> initialize() async {
    final config = Configuration.local([
      TransactionModel.schema,
      CategoryModel.schema,
      WalletModel.schema,
      BudgetModel.schema,
      RecurringTransactionModel.schema,
      SavingsGoalModel.schema,
    ], schemaVersion: 3);
    _realm = Realm(config);
  }

  void close() {
    _realm.close();
  }

  // Generic CRUD operations
  T? findById<T extends RealmObject>(String id) {
    return _realm.find<T>(id);
  }

  RealmResults<T> findAll<T extends RealmObject>() {
    return _realm.all<T>();
  }

  void add<T extends RealmObject>(T object) {
    _realm.write(() {
      _realm.add(object);
    });
  }

  void addAll<T extends RealmObject>(List<T> objects) {
    _realm.write(() {
      _realm.addAll(objects);
    });
  }

  void update<T extends RealmObject>(T object) {
    _realm.write(() {
      _realm.add(object, update: true);
    });
  }

  void delete<T extends RealmObject>(T object) {
    _realm.write(() {
      _realm.delete(object);
    });
  }

  void deleteById<T extends RealmObject>(String id) {
    final object = findById<T>(id);
    if (object != null) {
      delete(object);
    }
  }

  void deleteAll<T extends RealmObject>() {
    _realm.write(() {
      _realm.deleteAll<T>();
    });
  }

  // Query helpers
  RealmResults<T> query<T extends RealmObject>(
    String query, [
    List<Object?> args = const [],
  ]) {
    return _realm.query<T>(query, args);
  }
}
