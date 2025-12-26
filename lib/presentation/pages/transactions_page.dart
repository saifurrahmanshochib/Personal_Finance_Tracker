import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../core/widgets/transaction_list_item.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/app_settings.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/transaction_entity.dart';
import '../blocs/transaction/transaction_bloc.dart';
import '../blocs/transaction/transaction_state.dart';
import '../blocs/transaction/transaction_event.dart';
import '../blocs/category/category_bloc.dart';
import '../blocs/category/category_state.dart';

class TransactionsPage extends StatefulWidget {
  const TransactionsPage({super.key});

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  // Advanced filter state
  TransactionType? _selectedType;
  String? _selectedCategoryId;
  DateTime? _startDate;
  DateTime? _endDate;
  double? _minAmount;
  double? _maxAmount;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _resetFilters() {
    setState(() {
      _selectedType = null;
      _selectedCategoryId = null;
      _startDate = null;
      _endDate = null;
      _minAmount = null;
      _maxAmount = null;
      _searchQuery = '';
      _searchController.clear();
    });
  }

  bool get _hasActiveFilters =>
      _selectedType != null ||
      _selectedCategoryId != null ||
      _startDate != null ||
      _endDate != null ||
      _minAmount != null ||
      _maxAmount != null;

  List<TransactionEntity> _applyFilters(List<TransactionEntity> transactions) {
    var filtered = transactions;

    // Search filter
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((t) {
        return t.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            (t.note?.toLowerCase().contains(_searchQuery.toLowerCase()) ??
                false);
      }).toList();
    }

    // Type filter
    if (_selectedType != null) {
      filtered = filtered.where((t) => t.type == _selectedType).toList();
    }

    // Category filter
    if (_selectedCategoryId != null) {
      filtered = filtered
          .where((t) => t.categoryId == _selectedCategoryId)
          .toList();
    }

    // Date range filter
    if (_startDate != null) {
      filtered = filtered
          .where(
            (t) =>
                t.date.isAfter(_startDate!.subtract(const Duration(days: 1))),
          )
          .toList();
    }
    if (_endDate != null) {
      filtered = filtered
          .where((t) => t.date.isBefore(_endDate!.add(const Duration(days: 1))))
          .toList();
    }

    // Amount filter
    if (_minAmount != null) {
      filtered = filtered.where((t) => t.amount >= _minAmount!).toList();
    }
    if (_maxAmount != null) {
      filtered = filtered.where((t) => t.amount <= _maxAmount!).toList();
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settings = context.watch<AppSettings>();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Transactions',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (_hasActiveFilters)
                    TextButton.icon(
                      onPressed: _resetFilters,
                      icon: const Icon(Icons.clear_all, size: 18),
                      label: const Text('Clear'),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Search Bar with Filter Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) =>
                          setState(() => _searchQuery = value),
                      decoration: InputDecoration(
                        hintText: 'Search transactions...',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _searchQuery = '');
                                },
                                icon: const Icon(Icons.close_rounded),
                              )
                            : null,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: () => _showFilterSheet(context),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: _hasActiveFilters
                            ? theme.colorScheme.primary
                            : theme.cardTheme.color,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.tune_rounded,
                        color: _hasActiveFilters
                            ? Colors.white
                            : theme.colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Active Filter Chips
            if (_hasActiveFilters)
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    if (_selectedType != null)
                      _buildFilterChip(
                        label: _selectedType == TransactionType.income
                            ? 'Income'
                            : 'Expense',
                        color: _selectedType == TransactionType.income
                            ? AppTheme.incomeColor
                            : AppTheme.expenseColor,
                        onRemove: () => setState(() => _selectedType = null),
                      ),
                    if (_selectedCategoryId != null)
                      BlocBuilder<CategoryBloc, CategoryState>(
                        builder: (context, state) {
                          final category = state.getCategoryById(
                            _selectedCategoryId!,
                          );
                          return _buildFilterChip(
                            label: category?.name ?? 'Category',
                            color: category?.color ?? Colors.grey,
                            onRemove: () =>
                                setState(() => _selectedCategoryId = null),
                          );
                        },
                      ),
                    if (_startDate != null || _endDate != null)
                      _buildFilterChip(
                        label: _formatDateRange(),
                        color: Colors.blue,
                        onRemove: () => setState(() {
                          _startDate = null;
                          _endDate = null;
                        }),
                      ),
                    if (_minAmount != null || _maxAmount != null)
                      _buildFilterChip(
                        label: _formatAmountRange(),
                        color: Colors.purple,
                        onRemove: () => setState(() {
                          _minAmount = null;
                          _maxAmount = null;
                        }),
                      ),
                  ],
                ),
              ),

            const SizedBox(height: 8),

            // Transaction List
            Expanded(
              child: BlocBuilder<TransactionBloc, TransactionState>(
                builder: (context, transactionState) {
                  if (transactionState.status == TransactionStatus.loading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final filteredTransactions = _applyFilters(
                    transactionState.transactions,
                  );

                  if (filteredTransactions.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _hasActiveFilters
                                ? Icons.filter_alt_off_rounded
                                : Icons.search_off_rounded,
                            size: 64,
                            color: theme.textTheme.bodySmall?.color,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _hasActiveFilters
                                ? 'No matching transactions'
                                : _searchQuery.isNotEmpty
                                ? 'No results found'
                                : 'No transactions yet',
                            style: theme.textTheme.titleMedium,
                          ),
                          if (_hasActiveFilters) ...[
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: _resetFilters,
                              child: const Text('Clear all filters'),
                            ),
                          ],
                        ],
                      ),
                    );
                  }

                  // Group transactions by date
                  final groupedTransactions = _groupTransactionsByDate(
                    filteredTransactions,
                  );

                  return BlocBuilder<CategoryBloc, CategoryState>(
                    builder: (context, categoryState) {
                      return ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: groupedTransactions.length,
                        itemBuilder: (context, index) {
                          final entry = groupedTransactions.entries.elementAt(
                            index,
                          );
                          final date = entry.key;
                          final dayTransactions = entry.value;

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      DateFormatter.formatRelative(date),
                                      style: theme.textTheme.titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                    Text(
                                      DateFormatter.formatFull(date),
                                      style: theme.textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              ...dayTransactions.map((transaction) {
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
                              }),
                            ],
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 80), // Space for FAB
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required Color color,
    required VoidCallback onRemove,
  }) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withAlpha(26),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withAlpha(77)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: onRemove,
            child: Icon(Icons.close, size: 16, color: color),
          ),
        ],
      ),
    );
  }

  String _formatDateRange() {
    if (_startDate != null && _endDate != null) {
      return '${DateFormatter.formatShort(_startDate!)} - ${DateFormatter.formatShort(_endDate!)}';
    } else if (_startDate != null) {
      return 'From ${DateFormatter.formatShort(_startDate!)}';
    } else if (_endDate != null) {
      return 'Until ${DateFormatter.formatShort(_endDate!)}';
    }
    return 'Date range';
  }

  String _formatAmountRange() {
    if (_minAmount != null && _maxAmount != null) {
      return '\$${_minAmount!.toStringAsFixed(0)} - \$${_maxAmount!.toStringAsFixed(0)}';
    } else if (_minAmount != null) {
      return 'Min \$${_minAmount!.toStringAsFixed(0)}';
    } else if (_maxAmount != null) {
      return 'Max \$${_maxAmount!.toStringAsFixed(0)}';
    }
    return 'Amount range';
  }

  void _showFilterSheet(BuildContext context) {
    final theme = Theme.of(context);
    TransactionType? tempType = _selectedType;
    String? tempCategoryId = _selectedCategoryId;
    DateTime? tempStartDate = _startDate;
    DateTime? tempEndDate = _endDate;
    final minController = TextEditingController(
      text: _minAmount?.toString() ?? '',
    );
    final maxController = TextEditingController(
      text: _maxAmount?.toString() ?? '',
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => Container(
          height: MediaQuery.of(context).size.height * 0.75,
          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              // Handle bar
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // Header
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Advanced Filters',
                      style: theme.textTheme.headlineSmall,
                    ),
                    TextButton(
                      onPressed: () {
                        setSheetState(() {
                          tempType = null;
                          tempCategoryId = null;
                          tempStartDate = null;
                          tempEndDate = null;
                          minController.clear();
                          maxController.clear();
                        });
                      },
                      child: const Text('Reset'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Transaction Type
                      Text(
                        'Transaction Type',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildTypeOption(
                              label: 'All',
                              isSelected: tempType == null,
                              color: theme.colorScheme.primary,
                              onTap: () => setSheetState(() => tempType = null),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildTypeOption(
                              label: 'Income',
                              isSelected: tempType == TransactionType.income,
                              color: AppTheme.incomeColor,
                              onTap: () => setSheetState(
                                () => tempType = TransactionType.income,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildTypeOption(
                              label: 'Expense',
                              isSelected: tempType == TransactionType.expense,
                              color: AppTheme.expenseColor,
                              onTap: () => setSheetState(
                                () => tempType = TransactionType.expense,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Category
                      Text(
                        'Category',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      BlocBuilder<CategoryBloc, CategoryState>(
                        builder: (context, categoryState) {
                          return Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _buildCategoryChip(
                                label: 'All',
                                isSelected: tempCategoryId == null,
                                color: theme.colorScheme.primary,
                                onTap: () =>
                                    setSheetState(() => tempCategoryId = null),
                              ),
                              ...categoryState.categories.map(
                                (cat) => _buildCategoryChip(
                                  label: cat.name,
                                  isSelected: tempCategoryId == cat.id,
                                  color: cat.color,
                                  icon: cat.icon,
                                  onTap: () => setSheetState(
                                    () => tempCategoryId = cat.id,
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 24),

                      // Date Range
                      Text(
                        'Date Range',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () async {
                                final picked = await showDatePicker(
                                  context: context,
                                  initialDate: tempStartDate ?? DateTime.now(),
                                  firstDate: DateTime(2000),
                                  lastDate: DateTime(2100),
                                );
                                if (picked != null) {
                                  setSheetState(() => tempStartDate = picked);
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: theme.cardTheme.color,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.calendar_today, size: 18),
                                    const SizedBox(width: 8),
                                    Text(
                                      tempStartDate != null
                                          ? DateFormatter.formatShort(
                                              tempStartDate!,
                                            )
                                          : 'Start Date',
                                      style: theme.textTheme.bodyMedium,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8),
                            child: Text('to'),
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () async {
                                final picked = await showDatePicker(
                                  context: context,
                                  initialDate: tempEndDate ?? DateTime.now(),
                                  firstDate: DateTime(1900),
                                  lastDate: DateTime(3000),
                                );
                                if (picked != null) {
                                  setSheetState(() => tempEndDate = picked);
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: theme.cardTheme.color,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.calendar_today, size: 18),
                                    const SizedBox(width: 8),
                                    Text(
                                      tempEndDate != null
                                          ? DateFormatter.formatShort(
                                              tempEndDate!,
                                            )
                                          : 'End Date',
                                      style: theme.textTheme.bodyMedium,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Amount Range
                      Text(
                        'Amount Range',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: minController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                hintText: 'Min',
                                prefixText: '\$ ',
                              ),
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8),
                            child: Text('to'),
                          ),
                          Expanded(
                            child: TextField(
                              controller: maxController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                hintText: 'Max',
                                prefixText: '\$ ',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
              // Apply Button
              Padding(
                padding: const EdgeInsets.all(20),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _selectedType = tempType;
                        _selectedCategoryId = tempCategoryId;
                        _startDate = tempStartDate;
                        _endDate = tempEndDate;
                        _minAmount = double.tryParse(minController.text);
                        _maxAmount = double.tryParse(maxController.text);
                      });
                      Navigator.pop(sheetContext);
                    },
                    child: const Text('Apply Filters'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypeOption({
    required String label,
    required bool isSelected,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? color : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryChip({
    required String label,
    required bool isSelected,
    required Color color,
    IconData? icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color : color.withAlpha(26),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 16, color: isSelected ? Colors.white : color),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : color,
                fontWeight: FontWeight.w500,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Map<DateTime, List<TransactionEntity>> _groupTransactionsByDate(
    List<TransactionEntity> transactions,
  ) {
    final Map<DateTime, List<TransactionEntity>> grouped = {};

    for (final transaction in transactions) {
      final date = DateTime(
        transaction.date.year,
        transaction.date.month,
        transaction.date.day,
      );

      if (grouped.containsKey(date)) {
        grouped[date]!.add(transaction);
      } else {
        grouped[date] = [transaction];
      }
    }

    // Sort by date (newest first)
    final sortedEntries = grouped.entries.toList()
      ..sort((a, b) => b.key.compareTo(a.key));

    return Map.fromEntries(sortedEntries);
  }
}
