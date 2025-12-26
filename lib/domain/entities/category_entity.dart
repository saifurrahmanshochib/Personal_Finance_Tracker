import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class CategoryEntity extends Equatable {
  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final bool isIncome;
  final DateTime createdAt;

  const CategoryEntity({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.isIncome,
    required this.createdAt,
  });

  CategoryEntity copyWith({
    String? id,
    String? name,
    IconData? icon,
    Color? color,
    bool? isIncome,
    DateTime? createdAt,
  }) {
    return CategoryEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      isIncome: isIncome ?? this.isIncome,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [id, name, icon, color, isIncome, createdAt];

  // Default expense categories
  static List<CategoryEntity> get defaultExpenseCategories => [
        CategoryEntity(
          id: 'food',
          name: 'Food & Dining',
          icon: Icons.restaurant,
          color: const Color(0xFFFF6B6B),
          isIncome: false,
          createdAt: DateTime.now(),
        ),
        CategoryEntity(
          id: 'transport',
          name: 'Transportation',
          icon: Icons.directions_car,
          color: const Color(0xFF4ECDC4),
          isIncome: false,
          createdAt: DateTime.now(),
        ),
        CategoryEntity(
          id: 'shopping',
          name: 'Shopping',
          icon: Icons.shopping_bag,
          color: const Color(0xFFFFE66D),
          isIncome: false,
          createdAt: DateTime.now(),
        ),
        CategoryEntity(
          id: 'entertainment',
          name: 'Entertainment',
          icon: Icons.movie,
          color: const Color(0xFF95E1D3),
          isIncome: false,
          createdAt: DateTime.now(),
        ),
        CategoryEntity(
          id: 'bills',
          name: 'Bills & Utilities',
          icon: Icons.receipt_long,
          color: const Color(0xFFA8E6CF),
          isIncome: false,
          createdAt: DateTime.now(),
        ),
        CategoryEntity(
          id: 'health',
          name: 'Health & Medical',
          icon: Icons.medical_services,
          color: const Color(0xFFDCD6F7),
          isIncome: false,
          createdAt: DateTime.now(),
        ),
        CategoryEntity(
          id: 'education',
          name: 'Education',
          icon: Icons.school,
          color: const Color(0xFFF38181),
          isIncome: false,
          createdAt: DateTime.now(),
        ),
        CategoryEntity(
          id: 'other_expense',
          name: 'Other',
          icon: Icons.more_horiz,
          color: const Color(0xFFB8B8B8),
          isIncome: false,
          createdAt: DateTime.now(),
        ),
      ];

  // Default income categories
  static List<CategoryEntity> get defaultIncomeCategories => [
        CategoryEntity(
          id: 'salary',
          name: 'Salary',
          icon: Icons.work,
          color: const Color(0xFF4CAF50),
          isIncome: true,
          createdAt: DateTime.now(),
        ),
        CategoryEntity(
          id: 'freelance',
          name: 'Freelance',
          icon: Icons.laptop_mac,
          color: const Color(0xFF2196F3),
          isIncome: true,
          createdAt: DateTime.now(),
        ),
        CategoryEntity(
          id: 'investment',
          name: 'Investment',
          icon: Icons.trending_up,
          color: const Color(0xFF9C27B0),
          isIncome: true,
          createdAt: DateTime.now(),
        ),
        CategoryEntity(
          id: 'gift',
          name: 'Gift',
          icon: Icons.card_giftcard,
          color: const Color(0xFFE91E63),
          isIncome: true,
          createdAt: DateTime.now(),
        ),
        CategoryEntity(
          id: 'other_income',
          name: 'Other',
          icon: Icons.more_horiz,
          color: const Color(0xFF607D8B),
          isIncome: true,
          createdAt: DateTime.now(),
        ),
      ];
}
