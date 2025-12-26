import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../presentation/pages/main_screen.dart';
import '../../presentation/pages/add_transaction_page.dart';
import '../../presentation/pages/transactions_page.dart';
import '../../presentation/pages/analytics_page.dart';
import '../../presentation/pages/settings_page.dart';
import '../../presentation/pages/terms_of_service_page.dart';
import '../../presentation/pages/privacy_policy_page.dart';
import '../../presentation/pages/categories_page.dart';
import '../../presentation/pages/budgets_page.dart';
import '../../presentation/pages/accounts_page.dart';
import '../../presentation/blocs/transaction/transaction_bloc.dart';
import '../../presentation/blocs/category/category_bloc.dart';
import '../../presentation/pages/developer_page.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => const MainScreen(),
      ),
      GoRoute(
        path: '/add-transaction',
        name: 'add-transaction',
        pageBuilder: (context, state) {
          // Extract data from extra
          final extra = state.extra as Map<String, dynamic>?;

          return CustomTransitionPage(
            key: state.pageKey,
            child: AddTransactionPage(
              isIncome: extra?['isIncome'] as bool? ?? false,
              transactionId: extra?['transactionId'] as String?,
              transactionBloc: extra?['transactionBloc'] as TransactionBloc?,
              categoryBloc: extra?['categoryBloc'] as CategoryBloc?,
            ),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return SlideTransition(
                    position:
                        Tween<Offset>(
                          begin: const Offset(0, 1),
                          end: Offset.zero,
                        ).animate(
                          CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeOutCubic,
                          ),
                        ),
                    child: child,
                  );
                },
          );
        },
      ),
      GoRoute(
        path: '/edit-transaction/:id',
        name: 'edit-transaction',
        pageBuilder: (context, state) {
          final transactionId = state.pathParameters['id']!;
          final extra = state.extra;
          TransactionBloc? transactionBloc;
          CategoryBloc? categoryBloc;

          if (extra is Map<String, dynamic>) {
            transactionBloc = extra['transactionBloc'] as TransactionBloc?;
            categoryBloc = extra['categoryBloc'] as CategoryBloc?;
          }

          return CustomTransitionPage(
            key: state.pageKey,
            child: AddTransactionPage(
              transactionId: transactionId,
              transactionBloc: transactionBloc,
              categoryBloc: categoryBloc,
            ),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return SlideTransition(
                    position:
                        Tween<Offset>(
                          begin: const Offset(1, 0),
                          end: Offset.zero,
                        ).animate(
                          CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeOutCubic,
                          ),
                        ),
                    child: child,
                  );
                },
          );
        },
      ),
      GoRoute(
        path: '/transactions',
        name: 'transactions',
        builder: (context, state) => const TransactionsPage(),
      ),
      GoRoute(
        path: '/analytics',
        name: 'analytics',
        builder: (context, state) => const AnalyticsPage(),
      ),
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (context, state) => const SettingsPage(),
      ),
      GoRoute(
        path: '/terms-of-service',
        name: 'terms-of-service',
        builder: (context, state) => const TermsOfServicePage(),
      ),
      GoRoute(
        path: '/privacy-policy',
        name: 'privacy-policy',
        builder: (context, state) => const PrivacyPolicyPage(),
      ),
      GoRoute(
        path: '/categories',
        name: 'categories',
        builder: (context, state) => const CategoriesPage(),
      ),
      GoRoute(
        path: '/budgets',
        name: 'budgets',
        builder: (context, state) => const BudgetsPage(),
      ),
      GoRoute(
        path: '/accounts',
        name: 'accounts',
        builder: (context, state) => const AccountsPage(),
      ),
      GoRoute(
        path: '/developer',
        name: 'developer',
        builder: (context, state) => const DeveloperInfoPage(),
      ),
    ],
  );
}
