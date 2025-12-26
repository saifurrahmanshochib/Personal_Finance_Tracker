import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/repositories/category_repository.dart';
import 'category_event.dart';
import 'category_state.dart';

class CategoryBloc extends Bloc<CategoryEvent, CategoryState> {
  final CategoryRepository categoryRepository;

  CategoryBloc({required this.categoryRepository})
      : super(const CategoryState()) {
    on<LoadCategories>(_onLoadCategories);
    on<AddCategory>(_onAddCategory);
    on<UpdateCategory>(_onUpdateCategory);
    on<DeleteCategory>(_onDeleteCategory);
    on<InitializeDefaultCategories>(_onInitializeDefaultCategories);
  }

  Future<void> _onLoadCategories(
    LoadCategories event,
    Emitter<CategoryState> emit,
  ) async {
    emit(state.copyWith(status: CategoryStatus.loading));
    try {
      final categories = await categoryRepository.getAllCategories();
      final expenseCategories = await categoryRepository.getExpenseCategories();
      final incomeCategories = await categoryRepository.getIncomeCategories();

      emit(state.copyWith(
        status: CategoryStatus.success,
        categories: categories,
        expenseCategories: expenseCategories,
        incomeCategories: incomeCategories,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: CategoryStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onAddCategory(
    AddCategory event,
    Emitter<CategoryState> emit,
  ) async {
    try {
      await categoryRepository.addCategory(event.category);
      add(LoadCategories());
    } catch (e) {
      emit(state.copyWith(
        status: CategoryStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onUpdateCategory(
    UpdateCategory event,
    Emitter<CategoryState> emit,
  ) async {
    try {
      await categoryRepository.updateCategory(event.category);
      add(LoadCategories());
    } catch (e) {
      emit(state.copyWith(
        status: CategoryStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onDeleteCategory(
    DeleteCategory event,
    Emitter<CategoryState> emit,
  ) async {
    try {
      await categoryRepository.deleteCategory(event.id);
      add(LoadCategories());
    } catch (e) {
      emit(state.copyWith(
        status: CategoryStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onInitializeDefaultCategories(
    InitializeDefaultCategories event,
    Emitter<CategoryState> emit,
  ) async {
    try {
      await categoryRepository.initializeDefaultCategories();
      add(LoadCategories());
    } catch (e) {
      emit(state.copyWith(
        status: CategoryStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }
}
