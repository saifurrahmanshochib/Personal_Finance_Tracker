import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/app_settings.dart';
import '../../core/utils/toast_utils.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../domain/entities/category_entity.dart';
import '../blocs/transaction/transaction_bloc.dart';
import '../blocs/transaction/transaction_event.dart';
import '../blocs/category/category_bloc.dart';
import '../blocs/category/category_state.dart';

class AddTransactionPage extends StatefulWidget {
  final bool isIncome;
  final String? transactionId;
  final TransactionBloc? transactionBloc;
  final CategoryBloc? categoryBloc;

  const AddTransactionPage({
    super.key,
    this.isIncome = false,
    this.transactionId,
    this.transactionBloc,
    this.categoryBloc,
  });

  @override
  State<AddTransactionPage> createState() => _AddTransactionPageState();
}

class _AddTransactionPageState extends State<AddTransactionPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  late bool _isIncome;
  String? _selectedCategoryId;
  DateTime _selectedDate = DateTime.now();

  TransactionBloc? _transactionBloc;
  CategoryBloc? _categoryBloc;

  @override
  void initState() {
    super.initState();
    _isIncome = widget.isIncome;
    _transactionBloc = widget.transactionBloc;
    _categoryBloc = widget.categoryBloc;
  }

  bool _isDataLoaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isDataLoaded && widget.transactionId != null) {
      final bloc = widget.transactionBloc ?? context.read<TransactionBloc>();
      try {
        final transaction = bloc.state.transactions.firstWhere(
          (t) => t.id == widget.transactionId,
        );
        _titleController.text = transaction.title;
        _amountController.text = transaction.amount.toString();
        _noteController.text = transaction.note ?? '';
        _isIncome = transaction.isIncome;
        _selectedCategoryId = transaction.categoryId;
        _selectedDate = transaction.date;
        _isDataLoaded = true;
      } catch (e) {
        // Transaction not found or error
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEditing = widget.transactionId != null;
    final settings = context.watch<AppSettings>();
    final currencySymbol = CurrencyConfig.getSymbol(settings.currency);

    // Try to get BLoC from context if not passed
    _transactionBloc ??= context.read<TransactionBloc>();
    _categoryBloc ??= context.read<CategoryBloc>();

    final isDarkMode = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDarkMode
          ? theme.scaffoldBackgroundColor
          : (_isIncome
                ? AppTheme.incomeColor.withAlpha(25)
                : AppTheme.expenseColor.withAlpha(25)),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(isEditing ? 'Edit Transaction' : 'Add Transaction'),
        actions: [
          if (isEditing)
            IconButton(
              onPressed: _deleteTransaction,
              icon: const Icon(Icons.delete_outline),
              color: AppTheme.expenseColor,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Transaction Type Toggle
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: theme.cardTheme.color,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _buildTypeButton(
                      label: 'Expense',
                      isSelected: !_isIncome,
                      color: AppTheme.expenseColor,
                      onTap: () => setState(() {
                        _isIncome = false;
                        _selectedCategoryId = null;
                      }),
                    ),
                  ),
                  Expanded(
                    child: _buildTypeButton(
                      label: 'Income',
                      isSelected: _isIncome,
                      color: AppTheme.incomeColor,
                      onTap: () => setState(() {
                        _isIncome = true;
                        _selectedCategoryId = null;
                      }),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Amount Input
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: theme.cardTheme.color,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(
                      isDarkMode ? 51 : 8,
                    ), // Darker shadow in dark mode
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text('Amount', style: theme.textTheme.bodySmall),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        currencySymbol,
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: _isIncome
                              ? AppTheme.incomeColor
                              : AppTheme.expenseColor,
                        ),
                      ),
                      IntrinsicWidth(
                        child: TextFormField(
                          controller: _amountController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          maxLength: 16,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: _isIncome
                                ? AppTheme.incomeColor
                                : AppTheme.expenseColor,
                          ),
                          decoration: const InputDecoration(
                            hintText: '0.00',
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Enter amount';
                            }
                            if (double.tryParse(value) == null) {
                              return 'Invalid amount';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Title Input
            TextFormField(
              controller: _titleController,
              maxLength: 64,
              decoration: InputDecoration(
                labelText: 'Title',
                hintText: 'e.g., Grocery shopping',
                prefixIcon: const Icon(Icons.edit_outlined),
                filled: true,
                fillColor: theme.cardTheme.color,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a title';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Category Selection
            BlocBuilder<CategoryBloc, CategoryState>(
              bloc: _categoryBloc,
              builder: (context, state) {
                final categories = _isIncome
                    ? state.incomeCategories
                    : state.expenseCategories;

                if (categories.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: theme.cardTheme.color,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        const Icon(Icons.category_outlined, size: 32),
                        const SizedBox(height: 8),
                        Text(
                          'No categories available',
                          style: theme.textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Go to Categories in settings to add some',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  );
                }

                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.cardTheme.color,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Category', style: theme.textTheme.titleSmall),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: categories.map((category) {
                          final isSelected = _selectedCategoryId == category.id;
                          return _buildCategoryChip(category, isSelected);
                        }).toList(),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 16),

            // Date Selection
            InkWell(
              onTap: _selectDate,
              borderRadius: BorderRadius.circular(16),
              child: Container(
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
                        color: theme.colorScheme.primary.withAlpha(26),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.calendar_today_rounded,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Date', style: theme.textTheme.bodySmall),
                        Text(
                          _formatDate(_selectedDate),
                          style: theme.textTheme.titleMedium,
                        ),
                      ],
                    ),
                    const Spacer(),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: theme.textTheme.bodySmall?.color,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Note Input
            TextFormField(
              controller: _noteController,
              maxLines: 3,
              maxLength: 512,
              decoration: InputDecoration(
                labelText: 'Note (Optional)',
                hintText: 'Add a note...',
                alignLabelWithHint: true,
                prefixIcon: const Padding(
                  padding: EdgeInsets.only(bottom: 48),
                  child: Icon(Icons.note_outlined),
                ),
                filled: true,
                fillColor: theme.cardTheme.color,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Save Button
            SizedBox(
              height: 56,
              child: ElevatedButton(
                onPressed: _saveTransaction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isIncome
                      ? AppTheme.incomeColor
                      : AppTheme.expenseColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  isEditing ? 'Update Transaction' : 'Save Transaction',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeButton({
    required String label,
    required bool isSelected,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? color : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected
                  ? Colors.white
                  : Theme.of(context).textTheme.bodyMedium?.color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryChip(CategoryEntity category, bool isSelected) {
    return InkWell(
      onTap: () => setState(() {
        _selectedCategoryId = category.id;
      }),
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? category.color : category.color.withAlpha(26),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? category.color : category.color.withAlpha(77),
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              category.icon,
              size: 18,
              color: isSelected ? Colors.white : category.color,
            ),
            const SizedBox(width: 6),
            Text(
              category.name,
              style: TextStyle(
                color: isSelected ? Colors.white : category.color,
                fontWeight: FontWeight.w500,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dateOnly = DateTime(date.year, date.month, date.day);

    if (dateOnly == today) {
      return 'Today';
    } else if (dateOnly == today.subtract(const Duration(days: 1))) {
      return 'Yesterday';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: _isIncome ? AppTheme.incomeColor : AppTheme.expenseColor,
              onPrimary: Colors.white, // Text color on selected date
              onSurface: Theme.of(
                context,
              ).textTheme.bodyLarge?.color, // Calendar text color
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: _isIncome
                    ? AppTheme.incomeColor
                    : AppTheme.expenseColor, // Action buttons
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _saveTransaction() {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedCategoryId == null) {
      ToastUtils.show(context, 'Please select a category', isError: true);
      return;
    }

    final now = DateTime.now();
    final transaction = TransactionEntity(
      id: widget.transactionId ?? const Uuid().v4(),
      title: _titleController.text.trim(),
      amount: double.parse(_amountController.text),
      type: _isIncome ? TransactionType.income : TransactionType.expense,
      categoryId: _selectedCategoryId!,
      date: _selectedDate,
      note: _noteController.text.trim().isEmpty
          ? null
          : _noteController.text.trim(),
      createdAt: now,
      updatedAt: now,
    );

    if (widget.transactionId != null) {
      _transactionBloc?.add(UpdateTransaction(transaction));
    } else {
      _transactionBloc?.add(AddTransaction(transaction));
    }

    ToastUtils.show(
      context,
      widget.transactionId != null
          ? 'Transaction updated!'
          : 'Transaction added!',
    );

    context.pop();
  }

  void _deleteTransaction() {
    if (widget.transactionId == null) return;

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Transaction'),
        content: const Text(
          'Are you sure you want to delete this transaction?',
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              _transactionBloc?.add(DeleteTransaction(widget.transactionId!));
              Navigator.of(dialogContext).pop();
              context.pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.expenseColor,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
