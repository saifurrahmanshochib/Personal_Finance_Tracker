import 'package:equatable/equatable.dart';
import '../../../domain/entities/budget_entity.dart';

abstract class BudgetEvent extends Equatable {
  const BudgetEvent();

  @override
  List<Object?> get props => [];
}

class LoadBudgets extends BudgetEvent {}

class LoadBudgetsForMonth extends BudgetEvent {
  final int month;
  final int year;

  const LoadBudgetsForMonth({required this.month, required this.year});

  @override
  List<Object?> get props => [month, year];
}

class AddBudget extends BudgetEvent {
  final BudgetEntity budget;

  const AddBudget(this.budget);

  @override
  List<Object?> get props => [budget];
}

class UpdateBudget extends BudgetEvent {
  final BudgetEntity budget;

  const UpdateBudget(this.budget);

  @override
  List<Object?> get props => [budget];
}

class DeleteBudget extends BudgetEvent {
  final String id;

  const DeleteBudget(this.id);

  @override
  List<Object?> get props => [id];
}

class UpdateBudgetSpent extends BudgetEvent {
  final String budgetId;
  final double amount;

  const UpdateBudgetSpent({required this.budgetId, required this.amount});

  @override
  List<Object?> get props => [budgetId, amount];
}

class RecalculateBudgetSpending extends BudgetEvent {
  final String categoryId;
  final double totalSpent;

  const RecalculateBudgetSpending({
    required this.categoryId,
    required this.totalSpent,
  });

  @override
  List<Object?> get props => [categoryId, totalSpent];
}
