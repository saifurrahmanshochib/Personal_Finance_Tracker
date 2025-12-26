import '../../domain/entities/category_entity.dart';
import '../../domain/repositories/category_repository.dart';
import '../datasources/local_datasource.dart';
import '../models/category_model.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  final LocalDataSource localDataSource;

  CategoryRepositoryImpl({required this.localDataSource});

  @override
  Future<List<CategoryEntity>> getAllCategories() async {
    final models = await localDataSource.getAllCategories();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<CategoryEntity>> getExpenseCategories() async {
    final allCategories = await getAllCategories();
    return allCategories.where((c) => !c.isIncome).toList();
  }

  @override
  Future<List<CategoryEntity>> getIncomeCategories() async {
    final allCategories = await getAllCategories();
    return allCategories.where((c) => c.isIncome).toList();
  }

  @override
  Future<CategoryEntity?> getCategoryById(String id) async {
    final model = await localDataSource.getCategoryById(id);
    return model?.toEntity();
  }

  @override
  Future<void> addCategory(CategoryEntity category) async {
    final model = CategoryModel.fromEntity(category);
    await localDataSource.saveCategory(model);
  }

  @override
  Future<void> updateCategory(CategoryEntity category) async {
    final model = CategoryModel.fromEntity(category);
    await localDataSource.saveCategory(model);
  }

  @override
  Future<void> deleteCategory(String id) async {
    await localDataSource.deleteCategory(id);
  }

  @override
  Future<void> initializeDefaultCategories() async {
    final existingCategories = await getAllCategories();
    if (existingCategories.isEmpty) {
      // Add default expense categories
      for (final category in CategoryEntity.defaultExpenseCategories) {
        await addCategory(category);
      }
      // Add default income categories
      for (final category in CategoryEntity.defaultIncomeCategories) {
        await addCategory(category);
      }
    }
  }
}
