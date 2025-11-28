import 'package:get_it/get_it.dart';
import '../data/datasources/realm_database.dart';
import '../data/repositories/budget_repository_impl.dart';
import '../data/repositories/category_repository_impl.dart';
import '../data/repositories/transaction_repository_impl.dart';
import '../data/repositories/wallet_repository_impl.dart';
import '../data/repositories/recurring_transaction_repository_impl.dart';
import '../data/repositories/savings_goal_repository_impl.dart';
import '../domain/repositories/budget_repository.dart';
import '../domain/repositories/category_repository.dart';
import '../domain/repositories/transaction_repository.dart';
import '../domain/repositories/wallet_repository.dart';
import '../domain/repositories/recurring_transaction_repository.dart';
import '../domain/repositories/savings_goal_repository.dart';
import '../presentation/blocs/budget/budget_bloc.dart';
import '../presentation/blocs/category/category_bloc.dart';
import '../presentation/blocs/theme/theme_bloc.dart';
import '../presentation/blocs/transaction/transaction_bloc.dart';
import '../presentation/blocs/wallet/wallet_bloc.dart';
import '../presentation/blocs/recurring/recurring_bloc.dart';
import '../presentation/blocs/savings/savings_bloc.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies() async {
  // Database
  final database = RealmDatabase.instance;
  await database.initialize();
  getIt.registerSingleton<RealmDatabase>(database);

  // Repositories
  getIt.registerLazySingleton<TransactionRepository>(
    () => TransactionRepositoryImpl(getIt<RealmDatabase>()),
  );
  getIt.registerLazySingleton<CategoryRepository>(
    () => CategoryRepositoryImpl(getIt<RealmDatabase>()),
  );
  getIt.registerLazySingleton<WalletRepository>(
    () => WalletRepositoryImpl(getIt<RealmDatabase>()),
  );
  getIt.registerLazySingleton<BudgetRepository>(
    () => BudgetRepositoryImpl(getIt<RealmDatabase>()),
  );
  getIt.registerLazySingleton<RecurringTransactionRepository>(
    () => RecurringTransactionRepositoryImpl(getIt<RealmDatabase>()),
  );
  getIt.registerLazySingleton<SavingsGoalRepository>(
    () => SavingsGoalRepositoryImpl(getIt<RealmDatabase>()),
  );

  // BLoCs
  getIt.registerFactory<TransactionBloc>(
    () => TransactionBloc(
      transactionRepository: getIt<TransactionRepository>(),
      walletRepository: getIt<WalletRepository>(),
      budgetRepository: getIt<BudgetRepository>(),
    ),
  );
  getIt.registerFactory<CategoryBloc>(
    () => CategoryBloc(categoryRepository: getIt<CategoryRepository>()),
  );
  getIt.registerFactory<WalletBloc>(
    () => WalletBloc(walletRepository: getIt<WalletRepository>()),
  );
  getIt.registerFactory<BudgetBloc>(
    () => BudgetBloc(budgetRepository: getIt<BudgetRepository>()),
  );
  getIt.registerFactory<ThemeBloc>(() => ThemeBloc());
  getIt.registerFactory<RecurringBloc>(
    () => RecurringBloc(
      repository: getIt<RecurringTransactionRepository>(),
      transactionRepository: getIt<TransactionRepository>(),
      walletRepository: getIt<WalletRepository>(),
      budgetRepository: getIt<BudgetRepository>(),
    ),
  );
  getIt.registerFactory<SavingsBloc>(
    () => SavingsBloc(repository: getIt<SavingsGoalRepository>()),
  );
}
