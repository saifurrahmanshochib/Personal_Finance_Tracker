import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/repositories/transaction_repository.dart';

import '../../../core/services/notification_service.dart';
import '../../../core/utils/app_settings.dart';
import 'transaction_event.dart';
import 'transaction_state.dart';

class TransactionBloc extends Bloc<TransactionEvent, TransactionState> {
  final TransactionRepository transactionRepository;
  final AppSettings appSettings;

  TransactionBloc({
    required this.transactionRepository,
    required this.appSettings,
  }) : super(const TransactionState()) {
    on<LoadTransactions>(_onLoadTransactions);
    on<LoadTransactionsByDateRange>(_onLoadTransactionsByDateRange);
    on<AddTransaction>(_onAddTransaction);
    on<UpdateTransaction>(_onUpdateTransaction);
    on<DeleteTransaction>(_onDeleteTransaction);
    on<FilterTransactionsByCategory>(_onFilterByCategory);
  }

  Future<void> _onLoadTransactions(
    LoadTransactions event,
    Emitter<TransactionState> emit,
  ) async {
    emit(state.copyWith(status: TransactionStatus.loading));
    try {
      final transactions = await transactionRepository.getAllTransactions();
      final now = DateTime.now();
      final startOfMonth = DateTime(now.year, now.month, 1);
      final endOfMonth = DateTime(now.year, now.month + 1, 0);

      final totalIncome = await transactionRepository.getTotalIncome(
        startOfMonth,
        endOfMonth,
      );
      final totalExpense = await transactionRepository.getTotalExpense(
        startOfMonth,
        endOfMonth,
      );

      emit(
        state.copyWith(
          status: TransactionStatus.success,
          transactions: transactions,
          filteredTransactions: transactions,
          totalIncome: totalIncome,
          totalExpense: totalExpense,
          startDate: startOfMonth,
          endDate: endOfMonth,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: TransactionStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onLoadTransactionsByDateRange(
    LoadTransactionsByDateRange event,
    Emitter<TransactionState> emit,
  ) async {
    emit(state.copyWith(status: TransactionStatus.loading));
    try {
      final transactions = await transactionRepository
          .getTransactionsByDateRange(event.startDate, event.endDate);
      final totalIncome = await transactionRepository.getTotalIncome(
        event.startDate,
        event.endDate,
      );
      final totalExpense = await transactionRepository.getTotalExpense(
        event.startDate,
        event.endDate,
      );

      emit(
        state.copyWith(
          status: TransactionStatus.success,
          transactions: transactions,
          filteredTransactions: transactions,
          totalIncome: totalIncome,
          totalExpense: totalExpense,
          startDate: event.startDate,
          endDate: event.endDate,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: TransactionStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onAddTransaction(
    AddTransaction event,
    Emitter<TransactionState> emit,
  ) async {
    try {
      await transactionRepository.addTransaction(event.transaction);

      // Check for budget alert
      if (!event.transaction.isIncome && appSettings.budgetAlertsEnabled) {
        final currentMonth = DateTime.now();
        final transactions = await transactionRepository.getAllTransactions();
        final monthlyExpenses = transactions
            .where(
              (t) =>
                  !t.isIncome &&
                  t.date.year == currentMonth.year &&
                  t.date.month == currentMonth.month,
            )
            .fold(0.0, (sum, t) => sum + t.amount);

        // Simple check: if > 1000 (default) or appSettings.monthlyBudget if it existed
        // Since we don't have a global monthly budget in settings yet, we'll check against Income for now or a hardcoded safe limit?
        // Better: Let's assume a "Monthly Budget" is defined in AppSettings or we use the sum of Budgets.
        // For complexity, let's just alert if Expense > Income for part of the month?
        // Or simple: Alert if expenses > 90% of Income.

        final monthlyIncome = transactions
            .where(
              (t) =>
                  t.isIncome &&
                  t.date.year == currentMonth.year &&
                  t.date.month == currentMonth.month,
            )
            .fold(0.0, (sum, t) => sum + t.amount);

        if (monthlyIncome > 0 && monthlyExpenses > (monthlyIncome * 0.9)) {
          NotificationService().showBudgetAlert(
            title: 'Budget Alert ⚠️',
            body: 'You have used over 90% of your monthly income!',
          );
        }
      }

      add(LoadTransactions());
    } catch (e) {
      emit(
        state.copyWith(
          status: TransactionStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onUpdateTransaction(
    UpdateTransaction event,
    Emitter<TransactionState> emit,
  ) async {
    try {
      await transactionRepository.updateTransaction(event.transaction);
      add(LoadTransactions());
    } catch (e) {
      emit(
        state.copyWith(
          status: TransactionStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onDeleteTransaction(
    DeleteTransaction event,
    Emitter<TransactionState> emit,
  ) async {
    try {
      await transactionRepository.deleteTransaction(event.id);
      add(LoadTransactions());
    } catch (e) {
      emit(
        state.copyWith(
          status: TransactionStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  void _onFilterByCategory(
    FilterTransactionsByCategory event,
    Emitter<TransactionState> emit,
  ) {
    if (event.categoryId == null) {
      emit(
        state.copyWith(
          filteredTransactions: state.transactions,
          selectedCategoryId: null,
        ),
      );
    } else {
      final filtered = state.transactions
          .where((t) => t.categoryId == event.categoryId)
          .toList();
      emit(
        state.copyWith(
          filteredTransactions: filtered,
          selectedCategoryId: event.categoryId,
        ),
      );
    }
  }
}
