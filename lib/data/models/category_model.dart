import 'package:hive/hive.dart';
import 'package:flutter/material.dart';
import '../../domain/entities/category_entity.dart';

class CategoryModel {
  final String id;
  final String name;
  final int iconCodePoint;
  final String iconFontFamily;
  final int colorValue;
  final bool isIncome;
  final DateTime createdAt;

  CategoryModel({
    required this.id,
    required this.name,
    required this.iconCodePoint,
    required this.iconFontFamily,
    required this.colorValue,
    required this.isIncome,
    required this.createdAt,
  });

  // Convert from Entity to Model
  factory CategoryModel.fromEntity(CategoryEntity entity) {
    return CategoryModel(
      id: entity.id,
      name: entity.name,
      iconCodePoint: entity.icon.codePoint,
      iconFontFamily: entity.icon.fontFamily ?? 'MaterialIcons',
      colorValue: entity.color.toARGB32(),
      isIncome: entity.isIncome,
      createdAt: entity.createdAt,
    );
  }

  // Convert from Model to Entity
  CategoryEntity toEntity() {
    return CategoryEntity(
      id: id,
      name: name,
      icon: IconData(iconCodePoint, fontFamily: iconFontFamily),
      color: Color(colorValue),
      isIncome: isIncome,
      createdAt: createdAt,
    );
  }

  // Convert to Map for Hive storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'iconCodePoint': iconCodePoint,
      'iconFontFamily': iconFontFamily,
      'colorValue': colorValue,
      'isIncome': isIncome,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  // Create from Map
  factory CategoryModel.fromMap(Map<dynamic, dynamic> map) {
    return CategoryModel(
      id: map['id'] as String,
      name: map['name'] as String,
      iconCodePoint: map['iconCodePoint'] as int,
      iconFontFamily: map['iconFontFamily'] as String,
      colorValue: map['colorValue'] as int,
      isIncome: map['isIncome'] as bool,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
    );
  }
}

// Manual Hive TypeAdapter
class CategoryModelAdapter extends TypeAdapter<CategoryModel> {
  @override
  final int typeId = 1;

  @override
  CategoryModel read(BinaryReader reader) {
    final map = reader.readMap();
    return CategoryModel.fromMap(map);
  }

  @override
  void write(BinaryWriter writer, CategoryModel obj) {
    writer.writeMap(obj.toMap());
  }
}
