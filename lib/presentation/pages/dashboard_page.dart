import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../core/widgets/balance_card.dart';
import '../../core/widgets/transaction_list_item.dart';
import '../../core/utils/app_settings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/toast_utils.dart';
import '../blocs/transaction/transaction_bloc.dart';
import '../blocs/transaction/transaction_state.dart';
import '../blocs/transaction/transaction_event.dart';
import '../blocs/category/category_bloc.dart';
import '../blocs/category/category_state.dart';
import '../blocs/account/account_bloc.dart';
import '../blocs/account/account_state.dart';

class DashboardPage extends StatelessWidget {
  final Function(int)? onChangeTab;

  const DashboardPage({super.key, this.onChangeTab});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    final theme = Theme.of(context);

    // Personalized greeting based on time of day
    final hour = DateTime.now().hour;
    String greeting = 'Good morning';
    if (hour >= 12 && hour < 17) {
      greeting = 'Good afternoon';
    } else if (hour >= 17) {
      greeting = 'Good evening';
    }

    final userName = settings.userName.isEmpty ? 'there' : settings.userName;

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () async {
          context.read<TransactionBloc>().add(LoadTransactions());
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // App Bar
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$greeting, $userName! 👋',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.textTheme.bodySmall?.color,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Finance Tracker',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withAlpha(26),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: IconButton(
                        icon: Icon(
                          Icons.notifications_outlined,
                          color: theme.colorScheme.primary,
                        ),
                        onPressed: () {
                          ToastUtils.show(context, 'No new notifications');
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Balance Card
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: BlocBuilder<TransactionBloc, TransactionState>(
                  builder: (context, state) {
                    return BalanceCard(
                      totalBalance: state.totalIncome - state.totalExpense,
                      totalIncome: state.totalIncome,
                      totalExpense: state.totalExpense,
                      period: 'This Month',
                      currency: settings.currency,
                      onTap: () => onChangeTab?.call(2),
                    );
                  },
                ),
              ),
            ),

            // Savings Goal Progress (if set)
            if (settings.savingsGoal > 0)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: BlocBuilder<TransactionBloc, TransactionState>(
                    builder: (context, state) {
                      final saved = state.totalIncome - state.totalExpense;
                      final progress = (saved / settings.savingsGoal).clamp(
                        0.0,
                        1.0,
                      );

                      return Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: theme.cardTheme.color,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Savings Goal',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  '${(progress * 100).toInt()}%',
                                  style: TextStyle(
                                    color: AppTheme.incomeColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: progress,
                                backgroundColor: AppTheme.incomeColor.withAlpha(
                                  51,
                                ),
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  AppTheme.incomeColor,
                                ),
                                minHeight: 8,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${CurrencyConfig.format(saved.clamp(0, double.infinity), settings.currency)} / ${CurrencyConfig.format(settings.savingsGoal, settings.currency)}',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),

            // Quick Actions
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Quick Actions',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        _buildQuickAction(
                          context,
                          icon: Icons.trending_up_rounded,
                          label: 'Budget',
                          color: const Color(0xFF9C27B0),
                          onTap: () => context.push('/budgets'),
                        ),
                        const SizedBox(width: 12),
                        _buildQuickAction(
                          context,
                          icon: Icons.account_balance_wallet_rounded,
                          label: 'Accounts',
                          color: const Color(0xFF2196F3),
                          onTap: () => context.push('/accounts'),
                        ),
                        const SizedBox(width: 12),
                        _buildQuickAction(
                          context,
                          icon: Icons.category_rounded,
                          label: 'Categories',
                          color: const Color(0xFFFF9800),
                          onTap: () => context.push('/categories'),
                        ),
                        const SizedBox(width: 12),
                        _buildQuickAction(
                          context,
                          icon: Icons.analytics_rounded,
                          label: 'Analytics',
                          color: const Color(0xFF607D8B),
                          onTap: () => context.push('/analytics'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Account Summary
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                child: BlocBuilder<AccountBloc, AccountState>(
                  builder: (context, state) {
                    if (state.accounts.isEmpty) {
                      return const SizedBox.shrink();
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Accounts',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              CurrencyConfig.format(
                                state.totalBalance,
                                settings.currency,
                              ),
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 80,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: state.accounts.length,
                            itemBuilder: (context, index) {
                              final account = state.accounts[index];
                              return Container(
                                width: 140,
                                margin: EdgeInsets.only(
                                  right: index < state.accounts.length - 1
                                      ? 12
                                      : 0,
                                ),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: theme.cardTheme.color,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      account.name,
                                      style: theme.textTheme.bodySmall,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      CurrencyConfig.format(
                                        account.balance,
                                        settings.currency,
                                      ),
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),

            // Recent Transactions Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                child: _buildSectionHeader(
                  context,
                  'Recent Transactions',
                  onSeeAll: () => onChangeTab?.call(1),
                ),
              ),
            ),

            // Transaction List
            BlocBuilder<TransactionBloc, TransactionState>(
              builder: (context, transactionState) {
                if (transactionState.status == TransactionStatus.loading) {
                  return const SliverToBoxAdapter(
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: CircularProgressIndicator(),
                      ),
                    ),
                  );
                }

                if (transactionState.transactions.isEmpty) {
                  return SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary.withAlpha(26),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.receipt_long_rounded,
                              size: 48,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No transactions yet',
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Tap the + button to add your first transaction',
                            style: theme.textTheme.bodySmall,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final recentTransactions = transactionState.transactions
                    .take(5)
                    .toList();

                return BlocBuilder<CategoryBloc, CategoryState>(
                  builder: (context, categoryState) {
                    return SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final transaction = recentTransactions[index];
                          final category = categoryState.getCategoryById(
                            transaction.categoryId,
                          );

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: TransactionListItem(
                              transaction: transaction,
                              category: category,
                              currency: settings.currency,
                              onTap: () {
                                context.push(
                                  '/edit-transaction/${transaction.id}',
                                  extra: {
                                    'transactionBloc': context
                                        .read<TransactionBloc>(),
                                    'categoryBloc': context
                                        .read<CategoryBloc>(),
                                  },
                                );
                              },
                              onDelete: () {
                                context.read<TransactionBloc>().add(
                                  DeleteTransaction(transaction.id),
                                );
                              },
                            ),
                          );
                        }, childCount: recentTransactions.length),
                      ),
                    );
                  },
                );
              },
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickAction(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    VoidCallback? onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: color.withAlpha(26),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 8),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(
    BuildContext context,
    String title, {
    VoidCallback? onSeeAll,
  }) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        if (onSeeAll != null)
          TextButton(onPressed: onSeeAll, child: const Text('See All')),
      ],
    );
  }
}
