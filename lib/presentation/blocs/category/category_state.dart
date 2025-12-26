import 'package:equatable/equatable.dart';
import '../../../domain/entities/category_entity.dart';

enum CategoryStatus { initial, loading, success, failure }

class CategoryState extends Equatable {
  final CategoryStatus status;
  final List<CategoryEntity> categories;
  final List<CategoryEntity> expenseCategories;
  final List<CategoryEntity> incomeCategories;
  final String? errorMessage;

  const CategoryState({
    this.status = CategoryStatus.initial,
    this.categories = const [],
    this.expenseCategories = const [],
    this.incomeCategories = const [],
    this.errorMessage,
  });

  CategoryState copyWith({
    CategoryStatus? status,
    List<CategoryEntity>? categories,
    List<CategoryEntity>? expenseCategories,
    List<CategoryEntity>? incomeCategories,
    String? errorMessage,
  }) {
    return CategoryState(
      status: status ?? this.status,
      categories: categories ?? this.categories,
      expenseCategories: expenseCategories ?? this.expenseCategories,
      incomeCategories: incomeCategories ?? this.incomeCategories,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  CategoryEntity? getCategoryById(String id) {
    try {
      return categories.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  List<Object?> get props => [
        status,
        categories,
        expenseCategories,
        incomeCategories,
        errorMessage,
      ];
}
