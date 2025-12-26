import 'package:get_it/get_it.dart';
import 'data/datasources/local_datasource.dart';
import 'data/repositories/transaction_repository_impl.dart';
import 'data/repositories/category_repository_impl.dart';
import 'data/repositories/account_repository_impl.dart';
import 'data/repositories/budget_repository_impl.dart';
import 'domain/repositories/transaction_repository.dart';
import 'domain/repositories/category_repository.dart';
import 'domain/repositories/account_repository.dart';
import 'domain/repositories/budget_repository.dart';
import 'presentation/blocs/transaction/transaction_bloc.dart';
import 'presentation/blocs/category/category_bloc.dart';
import 'presentation/blocs/account/account_bloc.dart';
import 'presentation/blocs/budget/budget_bloc.dart';

import 'core/services/data_management_service.dart';
import 'core/utils/app_settings.dart';

final getIt = GetIt.instance;

Future<void> setupDependencies(AppSettings appSettings) async {
  // Register AppSettings
  getIt.registerSingleton<AppSettings>(appSettings);

  // Data Sources
  final localDataSource = LocalDataSource();
  await localDataSource.init();
  getIt.registerSingleton<LocalDataSource>(localDataSource);

  // Repositories
  getIt.registerLazySingleton<TransactionRepository>(
    () => TransactionRepositoryImpl(localDataSource: getIt<LocalDataSource>()),
  );

  getIt.registerLazySingleton<CategoryRepository>(
    () => CategoryRepositoryImpl(localDataSource: getIt<LocalDataSource>()),
  );

  getIt.registerLazySingleton<AccountRepository>(
    () => AccountRepositoryImpl(localDataSource: getIt<LocalDataSource>()),
  );

  getIt.registerLazySingleton<BudgetRepository>(
    () => BudgetRepositoryImpl(localDataSource: getIt<LocalDataSource>()),
  );

  // Services
  getIt.registerLazySingleton<DataManagementService>(
    () => DataManagementService(
      transactionRepository: getIt<TransactionRepository>(),
      localDataSource: getIt<LocalDataSource>(),
    ),
  );

  // BLoCs
  getIt.registerFactory<TransactionBloc>(
    () => TransactionBloc(
      transactionRepository: getIt<TransactionRepository>(),
      appSettings: getIt<AppSettings>(),
    ),
  );

  getIt.registerFactory<CategoryBloc>(
    () => CategoryBloc(categoryRepository: getIt<CategoryRepository>()),
  );

  getIt.registerFactory<AccountBloc>(
    () => AccountBloc(repository: getIt<AccountRepository>()),
  );

  getIt.registerFactory<BudgetBloc>(
    () => BudgetBloc(
      repository: getIt<BudgetRepository>(),
      transactionRepository: getIt<TransactionRepository>(),
    ),
  );
}
