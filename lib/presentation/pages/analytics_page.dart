import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/app_settings.dart';
import '../../core/utils/formatters.dart';
import '../blocs/transaction/transaction_bloc.dart';
import '../blocs/transaction/transaction_state.dart';
import '../blocs/category/category_bloc.dart';
import '../blocs/category/category_state.dart';
import '../blocs/budget/budget_bloc.dart';
import '../blocs/budget/budget_event.dart';
import '../blocs/budget/budget_state.dart';

class AnalyticsPage extends StatefulWidget {
  const AnalyticsPage({super.key});

  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage> {
  int _touchedIndex = -1;
  String _selectedFilter = 'This Month'; // 'This Month', 'Last Month', 'Custom'
  DateTimeRange? _customDateRange;

  late DateTime _startDate;
  late DateTime _endDate;

  @override
  void initState() {
    super.initState();
    _calculateDateRange();
    // Load initial data
    final now = DateTime.now();
    context.read<BudgetBloc>().add(
      LoadBudgetsForMonth(month: now.month, year: now.year),
    );
  }

  void _calculateDateRange() {
    final now = DateTime.now();

    if (_selectedFilter == 'This Month') {
      _startDate = DateTime(now.year, now.month, 1);
      _endDate = DateTime(now.year, now.month + 1, 0, 23, 59, 59);
    } else if (_selectedFilter == 'Last Month') {
      final lastMonth = DateTime(now.year, now.month - 1, 1);
      _startDate = lastMonth;
      _endDate = DateTime(lastMonth.year, lastMonth.month + 1, 0, 23, 59, 59);
    } else if (_selectedFilter == 'Custom' && _customDateRange != null) {
      _startDate = _customDateRange!.start;
      _endDate = _customDateRange!.end;
    } else {
      // Default fallback
      _startDate = DateTime(now.year, now.month, 1);
      _endDate = DateTime(now.year, now.month + 1, 0, 23, 59, 59);
    }
  }

  void _updateData() {
    _calculateDateRange();
    // Reload budgets for the new date range's start month
    context.read<BudgetBloc>().add(
      LoadBudgetsForMonth(month: _startDate.month, year: _startDate.year),
    );
  }

  Future<void> _selectDateRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000), // Allow wider past range
      lastDate: DateTime(2100), // Allow future range
      initialDateRange:
          _customDateRange ??
          DateTimeRange(start: DateTime(now.year, now.month, 1), end: now),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: AppTheme.primaryColor,
              onPrimary: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _customDateRange = picked;
        _updateData();
      });
    } else {
      if (_selectedFilter == 'Custom' && _customDateRange == null) {
        setState(() {
          _selectedFilter = 'This Month';
          _updateData();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settings = context.watch<AppSettings>();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with Filter
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Analytics',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _selectedFilter == 'Custom' && _customDateRange != null
                          ? '${DateFormatter.formatShort(_startDate)} - ${DateFormatter.formatShort(_endDate)}'
                          : _selectedFilter,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.textTheme.bodySmall?.color,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: theme.cardTheme.color,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: theme.dividerColor.withAlpha(50)),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedFilter,
                      icon: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 20,
                      ),
                      style: theme.textTheme.bodyMedium,
                      onChanged: (String? newValue) {
                        if (newValue != null) {
                          setState(() {
                            _selectedFilter = newValue;
                            if (newValue == 'Custom') {
                              _selectDateRange();
                            } else {
                              _updateData();
                            }
                          });
                        }
                      },
                      items: <String>['This Month', 'Last Month', 'Custom']
                          .map<DropdownMenuItem<String>>((String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(value),
                            );
                          })
                          .toList(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Summary Cards
            BlocBuilder<TransactionBloc, TransactionState>(
              builder: (context, state) {
                // Filter transactions for summary
                final filteredTransactions = state.transactions.where((t) {
                  return t.date.isAfter(
                        _startDate.subtract(const Duration(seconds: 1)),
                      ) &&
                      t.date.isBefore(_endDate.add(const Duration(seconds: 1)));
                }).toList();

                final totalIncome = filteredTransactions
                    .where((t) => t.isIncome)
                    .fold(0.0, (sum, t) => sum + t.amount);

                final totalExpense = filteredTransactions
                    .where((t) => t.isExpense)
                    .fold(0.0, (sum, t) => sum + t.amount);

                return Row(
                  children: [
                    Expanded(
                      child: _buildSummaryCard(
                        context,
                        label: 'Income',
                        amount: totalIncome,
                        color: AppTheme.incomeColor,
                        icon: Icons.arrow_downward_rounded,
                        currency: settings.currency,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildSummaryCard(
                        context,
                        label: 'Expense',
                        amount: totalExpense,
                        color: AppTheme.expenseColor,
                        icon: Icons.arrow_upward_rounded,
                        currency: settings.currency,
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),

            // Budget Analysis Chart
            _buildBudgetAnalysis(context, settings.currency),
            const SizedBox(height: 24),

            // Expense Pie Chart
            _buildExpenseChart(context),
            const SizedBox(height: 24),

            // Category Breakdown
            _buildCategoryBreakdown(context, settings.currency),
            const SizedBox(height: 100), // Space for bottom nav
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(
    BuildContext context, {
    required String label,
    required double amount,
    required Color color,
    required IconData icon,
    required String currency,
  }) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withAlpha(26),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              const Spacer(),
              Icon(
                amount > 0
                    ? Icons.trending_up_rounded
                    : Icons.trending_flat_rounded,
                color: color,
                size: 20,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(label, style: theme.textTheme.bodySmall),
          const SizedBox(height: 4),
          Text(
            CurrencyConfig.format(amount, currency),
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpenseChart(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Expense Distribution',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 24),
          BlocBuilder<TransactionBloc, TransactionState>(
            builder: (context, transactionState) {
              return BlocBuilder<CategoryBloc, CategoryState>(
                builder: (context, categoryState) {
                  // Filter transactions by date
                  final filteredTransactions = transactionState.transactions
                      .where((t) {
                        return t.date.isAfter(
                              _startDate.subtract(const Duration(seconds: 1)),
                            ) &&
                            t.date.isBefore(
                              _endDate.add(const Duration(seconds: 1)),
                            );
                      })
                      .toList();

                  // Calculate expenses by category
                  final Map<String, double> categoryExpenses = {};
                  double totalFilteredExpense = 0;

                  for (final transaction in filteredTransactions) {
                    if (transaction.isExpense) {
                      categoryExpenses[transaction.categoryId] =
                          (categoryExpenses[transaction.categoryId] ?? 0) +
                          transaction.amount;
                      totalFilteredExpense += transaction.amount;
                    }
                  }

                  if (categoryExpenses.isEmpty) {
                    return SizedBox(
                      height: 200,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.pie_chart_outline_rounded,
                              size: 48,
                              color: theme.textTheme.bodySmall?.color,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'No expense data for this period',
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  final sections = categoryExpenses.entries.map((entry) {
                    final category = categoryState.getCategoryById(entry.key);
                    final percentage = totalFilteredExpense > 0
                        ? (entry.value / totalFilteredExpense) * 100
                        : 0.0;

                    final isTouched =
                        categoryExpenses.keys.toList().indexOf(entry.key) ==
                        _touchedIndex;

                    final double radius = isTouched ? 75 : 60;
                    final double fontSize = isTouched ? 16 : 12;

                    return PieChartSectionData(
                      color: category?.color ?? Colors.grey,
                      value: entry.value,
                      title: '${percentage.toStringAsFixed(0)}%',
                      radius: radius,
                      titleStyle: TextStyle(
                        fontSize: fontSize,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        shadows: [
                          Shadow(
                            color: Colors.black.withAlpha(100),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      badgeWidget: isTouched
                          ? Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withAlpha(180),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                category?.name ?? 'Unknown',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                            )
                          : null,
                      badgePositionPercentageOffset: 1.3,
                    );
                  }).toList();

                  return SizedBox(
                    height: 250, // Increased height for badges
                    child: PieChart(
                      PieChartData(
                        pieTouchData: PieTouchData(
                          touchCallback:
                              (FlTouchEvent event, pieTouchResponse) {
                                setState(() {
                                  if (!event.isInterestedForInteractions ||
                                      pieTouchResponse == null ||
                                      pieTouchResponse.touchedSection == null) {
                                    _touchedIndex = -1;
                                    return;
                                  }
                                  _touchedIndex = pieTouchResponse
                                      .touchedSection!
                                      .touchedSectionIndex;
                                });
                              },
                        ),
                        sections: sections,
                        centerSpaceRadius: 40,
                        sectionsSpace: 2,
                      ),
                      swapAnimationDuration: const Duration(
                        milliseconds: 300,
                      ), // Smoother animation
                      swapAnimationCurve: Curves.easeInOut,
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetAnalysis(BuildContext context, String currency) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Budget vs Actual',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 24),
          BlocBuilder<BudgetBloc, BudgetState>(
            builder: (context, budgetState) {
              if (budgetState.budgets.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Text(
                      'No budgets set',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.textTheme.bodySmall?.color,
                      ),
                    ),
                  ),
                );
              }

              return BlocBuilder<CategoryBloc, CategoryState>(
                builder: (context, categoryState) {
                  // Calculate dynamic width: 60 pixels per category, min width 300, max constrained by screen if few items
                  final chartWidth = budgetState.budgets.length * 80.0;

                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SizedBox(
                      width: chartWidth < MediaQuery.of(context).size.width - 40
                          ? MediaQuery.of(context).size.width - 40
                          : chartWidth,
                      height: 250, // Increased height for better visibility
                      child: BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          maxY:
                              budgetState.budgets.fold<double>(
                                0,
                                (max, e) => e.amount > max
                                    ? e.amount
                                    : (e.spent > max ? e.spent : max),
                              ) *
                              1.2,
                          barTouchData: BarTouchData(
                            touchTooltipData: BarTouchTooltipData(
                              getTooltipItem:
                                  (group, groupIndex, rod, rodIndex) {
                                    final _ =
                                        budgetState.budgets[group.x.toInt()];
                                    final isBudget = rodIndex == 0;
                                    return BarTooltipItem(
                                      '${isBudget ? 'Budget' : 'Spent'}\n',
                                      TextStyle(
                                        color: isBudget
                                            ? Colors.blue
                                            : Colors.red,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      children: [
                                        TextSpan(
                                          text: CurrencyConfig.format(
                                            rod.toY,
                                            currency,
                                          ),
                                          style: TextStyle(
                                            color:
                                                theme.brightness ==
                                                    Brightness.dark
                                                ? Colors.white
                                                : Colors.black,
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                            ),
                          ),
                          titlesData: FlTitlesData(
                            show: true,
                            leftTitles: const AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: false,
                              ), // Hide left titles to save space
                            ),
                            topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 40,
                                getTitlesWidget: (value, meta) {
                                  if (value.toInt() >=
                                      budgetState.budgets.length) {
                                    return const Text('');
                                  }
                                  final budget =
                                      budgetState.budgets[value.toInt()];
                                  final category = categoryState
                                      .getCategoryById(budget.categoryId);
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 8.0),
                                    child: Column(
                                      children: [
                                        Icon(
                                          category?.icon ?? Icons.category,
                                          color: category?.color ?? Colors.grey,
                                          size: 20,
                                        ),
                                        /* 
                                        // Optional: Show name if needed, but icon is cleaner for compact view
                                        Text(
                                          category?.name.substring(0, min(3, category.name.length)) ?? '',
                                          style: TextStyle(fontSize: 10),
                                        ) 
                                        */
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          borderData: FlBorderData(show: false),
                          gridData: const FlGridData(show: false),
                          barGroups: budgetState.budgets.asMap().entries.map((
                            entry,
                          ) {
                            final index = entry.key;
                            final budget = entry.value;
                            return BarChartGroupData(
                              x: index,
                              barRods: [
                                BarChartRodData(
                                  toY: budget.amount,
                                  color: Colors.blue.withAlpha(128),
                                  width: 16,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                BarChartRodData(
                                  toY: budget.spent,
                                  color: budget.spent > budget.amount
                                      ? Colors.red
                                      : Colors.green,
                                  width: 16,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryBreakdown(BuildContext context, String currency) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Category Breakdown',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        BlocBuilder<TransactionBloc, TransactionState>(
          builder: (context, transactionState) {
            return BlocBuilder<CategoryBloc, CategoryState>(
              builder: (context, categoryState) {
                // Filter transactions by date
                final filteredTransactions = transactionState.transactions
                    .where((t) {
                      return t.date.isAfter(
                            _startDate.subtract(const Duration(seconds: 1)),
                          ) &&
                          t.date.isBefore(
                            _endDate.add(const Duration(seconds: 1)),
                          );
                    })
                    .toList();

                // Calculate expenses by category
                final Map<String, double> categoryExpenses = {};
                double totalFilteredExpense = 0;

                for (final transaction in filteredTransactions) {
                  if (transaction.isExpense) {
                    categoryExpenses[transaction.categoryId] =
                        (categoryExpenses[transaction.categoryId] ?? 0) +
                        transaction.amount;
                    totalFilteredExpense += transaction.amount;
                  }
                }

                if (categoryExpenses.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: theme.cardTheme.color,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Center(
                      child: Text(
                        'No expenses to display',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  );
                }

                // Sort by amount (highest first)
                final sortedEntries = categoryExpenses.entries.toList()
                  ..sort((a, b) => b.value.compareTo(a.value));

                return Column(
                  children: sortedEntries.map((entry) {
                    final category = categoryState.getCategoryById(entry.key);
                    final percentage = totalFilteredExpense > 0
                        ? (entry.value / totalFilteredExpense)
                        : 0.0;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: theme.cardTheme.color,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: (category?.color ?? Colors.grey).withAlpha(
                                26,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              category?.icon ?? Icons.category,
                              color: category?.color ?? Colors.grey,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  category?.name ?? 'Unknown',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: percentage,
                                    backgroundColor:
                                        (category?.color ?? Colors.grey)
                                            .withAlpha(26),
                                    valueColor: AlwaysStoppedAnimation(
                                      category?.color ?? Colors.grey,
                                    ),
                                    minHeight: 6,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 14),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                CurrencyConfig.format(entry.value, currency),
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '${(percentage * 100).toStringAsFixed(1)}%',
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
            );
          },
        ),
      ],
    );
  }
}
