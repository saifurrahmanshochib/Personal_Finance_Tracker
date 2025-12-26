import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/repositories/budget_repository.dart';
import '../../../domain/repositories/transaction_repository.dart';
import 'budget_event.dart';
import 'budget_state.dart';

class BudgetBloc extends Bloc<BudgetEvent, BudgetState> {
  final BudgetRepository repository;
  final TransactionRepository transactionRepository;

  BudgetBloc({required this.repository, required this.transactionRepository})
    : super(BudgetState()) {
    on<LoadBudgets>(_onLoadBudgets);
    on<LoadBudgetsForMonth>(_onLoadBudgetsForMonth);
    on<AddBudget>(_onAddBudget);
    on<UpdateBudget>(_onUpdateBudget);
    on<DeleteBudget>(_onDeleteBudget);
    on<UpdateBudgetSpent>(_onUpdateBudgetSpent);
    on<RecalculateBudgetSpending>(_onRecalculateBudgetSpending);
  }

  Future<void> _onLoadBudgets(
    LoadBudgets event,
    Emitter<BudgetState> emit,
  ) async {
    emit(state.copyWith(status: BudgetStatus.loading));
    try {
      final budgets = await repository.getAllBudgets();
      emit(state.copyWith(status: BudgetStatus.success, budgets: budgets));
    } catch (e) {
      emit(
        state.copyWith(
          status: BudgetStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onLoadBudgetsForMonth(
    LoadBudgetsForMonth event,
    Emitter<BudgetState> emit,
  ) async {
    emit(state.copyWith(status: BudgetStatus.loading));
    try {
      final budgets = await repository.getBudgetsByMonth(
        event.month,
        event.year,
      );

      // Calculate spending for each budget
      final startDate = DateTime(event.year, event.month, 1);
      final endDate = DateTime(
        event.year,
        event.month + 1,
        0,
      ); // Last day of month

      final expensesByCategory = await transactionRepository
          .getExpensesByCategory(startDate, endDate);

      final updatedBudgets = budgets.map((budget) {
        final spent = expensesByCategory[budget.categoryId] ?? 0.0;
        return budget.copyWith(spent: spent);
      }).toList();

      emit(
        state.copyWith(
          status: BudgetStatus.success,
          budgets: updatedBudgets,
          currentMonth: event.month,
          currentYear: event.year,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: BudgetStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onAddBudget(AddBudget event, Emitter<BudgetState> emit) async {
    try {
      await repository.addBudget(event.budget);
      add(LoadBudgets());
    } catch (e) {
      emit(
        state.copyWith(
          status: BudgetStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onUpdateBudget(
    UpdateBudget event,
    Emitter<BudgetState> emit,
  ) async {
    try {
      await repository.updateBudget(event.budget);
      add(LoadBudgets());
    } catch (e) {
      emit(
        state.copyWith(
          status: BudgetStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onDeleteBudget(
    DeleteBudget event,
    Emitter<BudgetState> emit,
  ) async {
    try {
      await repository.deleteBudget(event.id);
      add(LoadBudgets());
    } catch (e) {
      emit(
        state.copyWith(
          status: BudgetStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onUpdateBudgetSpent(
    UpdateBudgetSpent event,
    Emitter<BudgetState> emit,
  ) async {
    try {
      await repository.updateSpent(event.budgetId, event.amount);
      add(LoadBudgets());
    } catch (e) {
      emit(
        state.copyWith(
          status: BudgetStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onRecalculateBudgetSpending(
    RecalculateBudgetSpending event,
    Emitter<BudgetState> emit,
  ) async {
    try {
      // Find budget for this category in current month
      final budget = state.getBudgetByCategory(event.categoryId);
      if (budget != null) {
        final updatedBudget = budget.copyWith(spent: event.totalSpent);
        await repository.updateBudget(updatedBudget);
        add(LoadBudgets());
      }
    } catch (e) {
      // Silent fail
    }
  }
}
