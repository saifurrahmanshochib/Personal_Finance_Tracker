import 'package:hive/hive.dart';
import '../../domain/entities/transaction_entity.dart';

class TransactionModel {
  final String id;
  final String title;
  final double amount;
  final int typeIndex; // 0 = income, 1 = expense
  final String categoryId;
  final String? accountId;
  final DateTime date;
  final String? note;
  final DateTime createdAt;
  final DateTime updatedAt;

  TransactionModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.typeIndex,
    required this.categoryId,
    this.accountId,
    required this.date,
    this.note,
    required this.createdAt,
    required this.updatedAt,
  });

  // Convert from Entity to Model
  factory TransactionModel.fromEntity(TransactionEntity entity) {
    return TransactionModel(
      id: entity.id,
      title: entity.title,
      amount: entity.amount,
      typeIndex: entity.type == TransactionType.income ? 0 : 1,
      categoryId: entity.categoryId,
      accountId: entity.accountId,
      date: entity.date,
      note: entity.note,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  // Convert from Model to Entity
  TransactionEntity toEntity() {
    return TransactionEntity(
      id: id,
      title: title,
      amount: amount,
      type: typeIndex == 0 ? TransactionType.income : TransactionType.expense,
      categoryId: categoryId,
      accountId: accountId,
      date: date,
      note: note,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  // Convert to Map for Hive storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'typeIndex': typeIndex,
      'categoryId': categoryId,
      'accountId': accountId,
      'date': date.millisecondsSinceEpoch,
      'note': note,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
    };
  }

  // Create from Map
  factory TransactionModel.fromMap(Map<dynamic, dynamic> map) {
    return TransactionModel(
      id: map['id'] as String,
      title: map['title'] as String,
      amount: (map['amount'] as num).toDouble(),
      typeIndex: map['typeIndex'] as int,
      categoryId: map['categoryId'] as String,
      accountId: map['accountId'] as String?,
      date: DateTime.fromMillisecondsSinceEpoch(map['date'] as int),
      note: map['note'] as String?,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updatedAt'] as int),
    );
  }
}

// Manual Hive TypeAdapter
class TransactionModelAdapter extends TypeAdapter<TransactionModel> {
  @override
  final int typeId = 0;

  @override
  TransactionModel read(BinaryReader reader) {
    final map = reader.readMap();
    return TransactionModel.fromMap(map);
  }

  @override
  void write(BinaryWriter writer, TransactionModel obj) {
    writer.writeMap(obj.toMap());
  }
}
