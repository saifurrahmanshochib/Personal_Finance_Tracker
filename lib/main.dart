import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'core/utils/app_settings.dart';
import 'core/services/notification_service.dart';
import 'injection.dart';
import 'presentation/pages/onboarding_page.dart';
import 'presentation/blocs/transaction/transaction_bloc.dart';
import 'presentation/blocs/transaction/transaction_event.dart';
import 'presentation/blocs/category/category_bloc.dart';
import 'presentation/blocs/category/category_event.dart';
import 'presentation/blocs/account/account_bloc.dart';
import 'presentation/blocs/account/account_event.dart';
import 'presentation/blocs/budget/budget_bloc.dart';
import 'presentation/blocs/budget/budget_event.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize settings
  final appSettings = AppSettings();
  await appSettings.init();

  // Initialize notifications
  await NotificationService().init();

  // Initialize dependencies
  await setupDependencies(appSettings);

  runApp(FinanceTrackerApp(appSettings: appSettings));
}

class FinanceTrackerApp extends StatelessWidget {
  final AppSettings appSettings;

  const FinanceTrackerApp({super.key, required this.appSettings});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<TransactionBloc>(
          create: (context) =>
              getIt<TransactionBloc>()..add(LoadTransactions()),
        ),
        BlocProvider<CategoryBloc>(
          create: (context) => getIt<CategoryBloc>()
            ..add(InitializeDefaultCategories())
            ..add(LoadCategories()),
        ),
        BlocProvider<AccountBloc>(
          create: (context) => getIt<AccountBloc>()
            ..add(InitializeDefaultAccount())
            ..add(LoadAccounts()),
        ),
        BlocProvider<BudgetBloc>(
          create: (context) => getIt<BudgetBloc>()..add(LoadBudgets()),
        ),
      ],
      child: ChangeNotifierProvider.value(
        value: appSettings,
        child: Consumer<AppSettings>(
          builder: (context, settings, child) {
            // Update system UI based on theme
            final brightness = settings.themeMode == ThemeMode.dark
                ? Brightness.light
                : Brightness.dark;

            SystemChrome.setSystemUIOverlayStyle(
              SystemUiOverlayStyle(
                statusBarColor: Colors.transparent,
                statusBarIconBrightness: brightness,
                systemNavigationBarColor: settings.themeMode == ThemeMode.dark
                    ? AppTheme.backgroundDark
                    : Colors.white,
                systemNavigationBarIconBrightness: brightness,
              ),
            );

            // Show onboarding if not completed
            if (!settings.onboardingCompleted) {
              return MaterialApp(
                title: 'Finance Tracker',
                debugShowCheckedModeBanner: false,
                theme: AppTheme.lightTheme,
                darkTheme: AppTheme.darkTheme,
                themeMode: settings.themeMode,
                home: OnboardingPage(settings: settings),
              );
            }

            return MaterialApp.router(
              title: 'Finance Tracker',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: settings.themeMode,
              routerConfig: AppRouter.router,
            );
          },
        ),
      ),
    );
  }
}
