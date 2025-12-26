import 'package:hive/hive.dart';
import '../../domain/entities/budget_entity.dart';

class BudgetModel {
  final String id;
  final String categoryId;
  final double amount;
  final double spent;
  final int month;
  final int year;
  final DateTime createdAt;
  final DateTime updatedAt;

  BudgetModel({
    required this.id,
    required this.categoryId,
    required this.amount,
    required this.spent,
    required this.month,
    required this.year,
    required this.createdAt,
    required this.updatedAt,
  });

  // Convert from Entity to Model
  factory BudgetModel.fromEntity(BudgetEntity entity) {
    return BudgetModel(
      id: entity.id,
      categoryId: entity.categoryId,
      amount: entity.amount,
      spent: entity.spent,
      month: entity.month,
      year: entity.year,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  // Convert from Model to Entity
  BudgetEntity toEntity() {
    return BudgetEntity(
      id: id,
      categoryId: categoryId,
      amount: amount,
      spent: spent,
      month: month,
      year: year,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  // Convert to Map for Hive storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'categoryId': categoryId,
      'amount': amount,
      'spent': spent,
      'month': month,
      'year': year,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
    };
  }

  // Create from Map
  factory BudgetModel.fromMap(Map<dynamic, dynamic> map) {
    return BudgetModel(
      id: map['id'] as String,
      categoryId: map['categoryId'] as String,
      amount: (map['amount'] as num).toDouble(),
      spent: (map['spent'] as num).toDouble(),
      month: map['month'] as int,
      year: map['year'] as int,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updatedAt'] as int),
    );
  }
}

// Manual Hive TypeAdapter
class BudgetModelAdapter extends TypeAdapter<BudgetModel> {
  @override
  final int typeId = 3;

  @override
  BudgetModel read(BinaryReader reader) {
    final map = reader.readMap();
    return BudgetModel.fromMap(map);
  }

  @override
  void write(BinaryWriter writer, BudgetModel obj) {
    writer.writeMap(obj.toMap());
  }
}
