import '../entities/budget_entity.dart';

abstract class BudgetRepository {
  Future<List<BudgetEntity>> getAllBudgets();
  Future<List<BudgetEntity>> getBudgetsByMonth(int month, int year);
  Future<BudgetEntity?> getBudgetByCategoryAndMonth(
    String categoryId,
    int month,
    int year,
  );
  Future<void> addBudget(BudgetEntity budget);
  Future<void> updateBudget(BudgetEntity budget);
  Future<void> deleteBudget(String id);
  Future<void> updateSpent(String budgetId, double amount);
}
