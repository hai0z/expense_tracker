import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'core/theme/app_theme.dart';
import 'di/injection.dart';
import 'presentation/blocs/budget/budget_bloc.dart';
import 'presentation/blocs/category/category_bloc.dart';
import 'presentation/blocs/theme/theme_bloc.dart';
import 'presentation/blocs/transaction/transaction_bloc.dart';
import 'presentation/blocs/wallet/wallet_bloc.dart';
import 'presentation/blocs/recurring/recurring_bloc.dart';
import 'presentation/blocs/savings/savings_bloc.dart';
import 'presentation/pages/main/main_page.dart';
import 'data/datasources/default_data.dart';
import 'domain/repositories/category_repository.dart';
import 'domain/repositories/wallet_repository.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize date formatting for Vietnamese
  await initializeDateFormatting('vi_VN', null);

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Configure dependencies
  await configureDependencies();

  // Initialize default data if needed
  await _initializeDefaultData();

  runApp(const ExpenseTrackerApp());
}

Future<void> _initializeDefaultData() async {
  final categoryRepo = getIt<CategoryRepository>();
  final walletRepo = getIt<WalletRepository>();

  // Check if categories exist
  final categories = await categoryRepo.getAllCategories();
  if (categories.isEmpty) {
    for (final category in DefaultData.defaultCategories) {
      await categoryRepo.addCategory(category);
    }
  }

  // Check if wallets exist
  final wallets = await walletRepo.getAllWallets();
  if (wallets.isEmpty) {
    await walletRepo.addWallet(DefaultData.defaultWallet);
  }
}

class ExpenseTrackerApp extends StatelessWidget {
  const ExpenseTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<ThemeBloc>()),
        BlocProvider(create: (_) => getIt<TransactionBloc>()),
        BlocProvider(create: (_) => getIt<CategoryBloc>()),
        BlocProvider(create: (_) => getIt<WalletBloc>()),
        BlocProvider(create: (_) => getIt<BudgetBloc>()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) =>
                getIt<RecurringBloc>()..add(AutoExecuteDueTransactions()),
          ),
          BlocProvider(create: (_) => getIt<SavingsBloc>()),
        ],
        child: BlocBuilder<ThemeBloc, ThemeState>(
          builder: (context, state) {
            return MaterialApp(
              title: 'Expense Tracker',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: state.themeMode,
              home: const MainPage(),
            );
          },
        ),
      ),
    );
  }
}
