import 'package:equatable/equatable.dart';
import '../../../domain/entities/budget_entity.dart';

enum BudgetStatus { initial, loading, success, failure }

class BudgetState extends Equatable {
  final BudgetStatus status;
  final List<BudgetEntity> budgets;
  final int currentMonth;
  final int currentYear;
  final String? errorMessage;

  BudgetState({
    this.status = BudgetStatus.initial,
    this.budgets = const [],
    int? currentMonth,
    int? currentYear,
    this.errorMessage,
  }) : currentMonth = currentMonth ?? DateTime.now().month,
       currentYear = currentYear ?? DateTime.now().year;

  double get totalBudget => budgets.fold(0.0, (sum, b) => sum + b.amount);
  double get totalSpent => budgets.fold(0.0, (sum, b) => sum + b.spent);
  double get totalRemaining => totalBudget - totalSpent;
  double get overallPercentage =>
      totalBudget > 0 ? (totalSpent / totalBudget) * 100 : 0;

  List<BudgetEntity> get currentMonthBudgets {
    return budgets
        .where((b) => b.month == currentMonth && b.year == currentYear)
        .toList();
  }

  List<BudgetEntity> get overBudgetItems {
    return budgets.where((b) => b.isOverBudget).toList();
  }

  List<BudgetEntity> get warningBudgetItems {
    return budgets.where((b) => b.isWarning && !b.isOverBudget).toList();
  }

  BudgetEntity? getBudgetByCategory(String categoryId) {
    try {
      return budgets.firstWhere(
        (b) =>
            b.categoryId == categoryId &&
            b.month == currentMonth &&
            b.year == currentYear,
      );
    } catch (_) {
      return null;
    }
  }

  BudgetState copyWith({
    BudgetStatus? status,
    List<BudgetEntity>? budgets,
    int? currentMonth,
    int? currentYear,
    String? errorMessage,
  }) {
    return BudgetState(
      status: status ?? this.status,
      budgets: budgets ?? this.budgets,
      currentMonth: currentMonth ?? this.currentMonth,
      currentYear: currentYear ?? this.currentYear,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    budgets,
    currentMonth,
    currentYear,
    errorMessage,
  ];
}
