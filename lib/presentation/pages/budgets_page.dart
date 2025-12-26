import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/app_settings.dart';

import '../../domain/entities/budget_entity.dart';
import '../../domain/entities/category_entity.dart';
import '../blocs/budget/budget_bloc.dart';
import '../blocs/budget/budget_event.dart';
import '../blocs/budget/budget_state.dart';
import '../blocs/category/category_bloc.dart';
import '../blocs/category/category_state.dart';

class BudgetsPage extends StatefulWidget {
  const BudgetsPage({super.key});

  @override
  State<BudgetsPage> createState() => _BudgetsPageState();
}

class _BudgetsPageState extends State<BudgetsPage> {
  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    context.read<BudgetBloc>().add(
      LoadBudgetsForMonth(month: now.month, year: now.year),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settings = context.watch<AppSettings>();

    return Scaffold(
      appBar: AppBar(title: const Text('Monthly Budgets')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddBudgetDialog(context),
        child: const Icon(Icons.add),
      ),
      body: BlocConsumer<BudgetBloc, BudgetState>(
        listener: (context, state) {
          if (state.status == BudgetStatus.failure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage ?? 'An error occurred'),
              ),
            );
          }
        },
        builder: (context, state) {
          if (state.status == BudgetStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.budgets.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withAlpha(26),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.pie_chart_outline_rounded,
                      size: 64,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'No budgets yet',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Create a budget to track your spending',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.textTheme.bodySmall?.color,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () => _showAddBudgetDialog(context),
                    icon: const Icon(Icons.add),
                    label: const Text('Create Budget'),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              final now = DateTime.now();
              context.read<BudgetBloc>().add(
                LoadBudgetsForMonth(month: now.month, year: now.year),
              );
            },
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // Summary Card
                _buildSummaryCard(context, state, settings.currency),
                const SizedBox(height: 24),

                // Budget List
                Text(
                  'Your Budgets',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                ...state.budgets.map((budget) {
                  return BlocBuilder<CategoryBloc, CategoryState>(
                    builder: (context, categoryState) {
                      final category = categoryState.getCategoryById(
                        budget.categoryId,
                      );
                      return _buildBudgetCard(
                        context,
                        budget,
                        category,
                        settings.currency,
                      );
                    },
                  );
                }),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSummaryCard(
    BuildContext context,
    BudgetState state,
    String currency,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.primaryColor, AppTheme.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withAlpha(77),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total Budget',
                    style: TextStyle(
                      color: Colors.white.withAlpha(204),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    CurrencyConfig.format(state.totalBudget, currency),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Spent',
                    style: TextStyle(
                      color: Colors.white.withAlpha(204),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    CurrencyConfig.format(state.totalSpent, currency),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: state.totalBudget > 0
                  ? (state.totalSpent / state.totalBudget).clamp(0.0, 1.0)
                  : 0.0,
              backgroundColor: Colors.white.withAlpha(51),
              valueColor: const AlwaysStoppedAnimation(Colors.white),
              minHeight: 10,
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              'Remaining: ${CurrencyConfig.format(state.totalRemaining, currency)}',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetCard(
    BuildContext context,
    BudgetEntity budget,
    CategoryEntity? category,
    String currency,
  ) {
    final theme = Theme.of(context);
    final percentage = budget.percentage;
    final isOverBudget = budget.isOverBudget;
    final isWarning = budget.isWarning;

    Color progressColor = AppTheme.primaryColor;
    if (isOverBudget) {
      progressColor = AppTheme.expenseColor;
    } else if (isWarning) {
      progressColor = Colors.orange;
    } else {
      progressColor = category?.color ?? AppTheme.primaryColor;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: (category?.color ?? Colors.grey).withAlpha(26),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    category?.icon ?? Icons.category,
                    color: category?.color ?? Colors.grey,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category?.name ?? 'Unknown Category',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${(percentage * 100).toStringAsFixed(0)}% used',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: isOverBudget ? AppTheme.expenseColor : null,
                          fontWeight: isOverBudget ? FontWeight.bold : null,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'edit') {
                      _showAddBudgetDialog(context, budget: budget);
                    } else if (value == 'delete') {
                      context.read<BudgetBloc>().add(DeleteBudget(budget.id));
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit, size: 20),
                          SizedBox(width: 8),
                          Text('Edit'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, size: 20, color: Colors.red),
                          SizedBox(width: 8),
                          Text('Delete', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: percentage,
                backgroundColor: theme.brightness == Brightness.dark
                    ? Colors.grey[800]
                    : Colors.grey[200],
                valueColor: AlwaysStoppedAnimation(progressColor),
                minHeight: 12,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  CurrencyConfig.format(budget.spent, currency),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: progressColor,
                  ),
                ),
                Text(
                  'of ${CurrencyConfig.format(budget.amount, currency)}',
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showAddBudgetDialog(BuildContext context, {BudgetEntity? budget}) {
    final isEditing = budget != null;
    final amountController = TextEditingController(
      text: isEditing ? budget.amount.toString() : '',
    );
    String? selectedCategoryId = isEditing ? budget.categoryId : null;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(isEditing ? 'Edit Budget' : 'Create Budget'),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              BlocBuilder<CategoryBloc, CategoryState>(
                builder: (context, state) {
                  final expenseCategories = state.expenseCategories;
                  final budgets = context.read<BudgetBloc>().state.budgets;
                  final usedCategoryIds = budgets
                      .map((b) => b.categoryId)
                      .toSet();

                  // Filter categories: keep if not used OR if it's the current budget's category (editing mode)
                  final availableCategories = expenseCategories.where((
                    category,
                  ) {
                    if (isEditing && category.id == budget.categoryId)
                      return true;
                    return !usedCategoryIds.contains(category.id);
                  }).toList();

                  if (availableCategories.isEmpty) {
                    return const Text(
                      'All expense categories already have budgets.',
                    );
                  }

                  return DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      border: OutlineInputBorder(),
                    ),
                    value: selectedCategoryId,
                    items: availableCategories.map((category) {
                      return DropdownMenuItem(
                        value: category.id,
                        child: Row(
                          children: [
                            Icon(
                              category.icon,
                              color: category.color,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Text(category.name),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: isEditing
                        ? null
                        : (value) {
                            // Prevent changing category in edit mode
                            setDialogState(() => selectedCategoryId = value);
                          },
                  );
                },
              ),
              const SizedBox(height: 16),
              Builder(
                builder: (context) {
                  final settings = context.watch<AppSettings>();
                  return TextField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    maxLength: 16,
                    decoration: InputDecoration(
                      labelText: 'Budget Limit',
                      border: const OutlineInputBorder(),
                      prefixText:
                          '${CurrencyConfig.getSymbol(settings.currency)} ',
                    ),
                  );
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (selectedCategoryId == null ||
                    amountController.text.isEmpty) {
                  return;
                }

                final amount = double.tryParse(amountController.text) ?? 0;
                final now = DateTime.now();

                if (isEditing) {
                  final updatedBudget = budget.copyWith(
                    amount: amount,
                    updatedAt: now,
                  );
                  context.read<BudgetBloc>().add(UpdateBudget(updatedBudget));
                } else {
                  final newBudget = BudgetEntity(
                    id: const Uuid().v4(),
                    categoryId: selectedCategoryId ?? '',
                    amount: amount,
                    month: now.month,
                    year: now.year,
                    createdAt: now,
                    updatedAt: now,
                  );
                  context.read<BudgetBloc>().add(AddBudget(newBudget));
                }

                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      isEditing ? 'Budget updated' : 'Budget created',
                    ),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              child: Text(isEditing ? 'Save' : 'Create'),
            ),
          ],
        ),
      ),
    );
  }
}
