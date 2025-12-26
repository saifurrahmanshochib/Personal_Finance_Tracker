import '../../domain/entities/budget_entity.dart';
import '../../domain/repositories/budget_repository.dart';
import '../datasources/local_datasource.dart';
import '../models/budget_model.dart';

class BudgetRepositoryImpl implements BudgetRepository {
  final LocalDataSource localDataSource;

  BudgetRepositoryImpl({required this.localDataSource});

  @override
  Future<List<BudgetEntity>> getAllBudgets() async {
    final models = await localDataSource.getAllBudgets();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<BudgetEntity>> getBudgetsByMonth(int month, int year) async {
    final allBudgets = await getAllBudgets();
    return allBudgets.where((b) => b.month == month && b.year == year).toList();
  }

  @override
  Future<BudgetEntity?> getBudgetByCategoryAndMonth(
    String categoryId,
    int month,
    int year,
  ) async {
    final allBudgets = await getAllBudgets();
    try {
      return allBudgets.firstWhere(
        (b) => b.categoryId == categoryId && b.month == month && b.year == year,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> addBudget(BudgetEntity budget) async {
    final model = BudgetModel.fromEntity(budget);
    await localDataSource.saveBudget(model);
  }

  @override
  Future<void> updateBudget(BudgetEntity budget) async {
    final model = BudgetModel.fromEntity(budget);
    await localDataSource.saveBudget(model);
  }

  @override
  Future<void> deleteBudget(String id) async {
    await localDataSource.deleteBudget(id);
  }

  @override
  Future<void> updateSpent(String budgetId, double amount) async {
    final models = await localDataSource.getAllBudgets();
    try {
      final model = models.firstWhere((b) => b.id == budgetId);
      final budget = model.toEntity();
      final updatedBudget = budget.copyWith(
        spent: amount,
        updatedAt: DateTime.now(),
      );
      await updateBudget(updatedBudget);
    } catch (_) {
      // Budget not found
    }
  }
}
