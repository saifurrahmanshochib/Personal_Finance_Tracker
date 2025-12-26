import 'package:hive/hive.dart';
import 'package:flutter/material.dart';
import '../../domain/entities/account_entity.dart';

class AccountModel {
  final String id;
  final String name;
  final int typeIndex;
  final double balance;
  final int colorValue;
  final int iconCodePoint;
  final String iconFontFamily;
  final String? currency;
  final bool isDefault;
  final DateTime createdAt;
  final DateTime updatedAt;

  AccountModel({
    required this.id,
    required this.name,
    required this.typeIndex,
    required this.balance,
    required this.colorValue,
    required this.iconCodePoint,
    required this.iconFontFamily,
    this.currency,
    required this.isDefault,
    required this.createdAt,
    required this.updatedAt,
  });

  // Convert from Entity to Model
  factory AccountModel.fromEntity(AccountEntity entity) {
    return AccountModel(
      id: entity.id,
      name: entity.name,
      typeIndex: entity.type.index,
      balance: entity.balance,
      colorValue: entity.color.toARGB32(),
      iconCodePoint: entity.icon.codePoint,
      iconFontFamily: entity.icon.fontFamily ?? 'MaterialIcons',
      currency: entity.currency,
      isDefault: entity.isDefault,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  // Convert from Model to Entity
  AccountEntity toEntity() {
    return AccountEntity(
      id: id,
      name: name,
      type: AccountType.values[typeIndex],
      balance: balance,
      color: Color(colorValue),
      icon: IconData(iconCodePoint, fontFamily: iconFontFamily),
      currency: currency,
      isDefault: isDefault,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  // Convert to Map for Hive storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'typeIndex': typeIndex,
      'balance': balance,
      'colorValue': colorValue,
      'iconCodePoint': iconCodePoint,
      'iconFontFamily': iconFontFamily,
      'currency': currency,
      'isDefault': isDefault,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
    };
  }

  // Create from Map
  factory AccountModel.fromMap(Map<dynamic, dynamic> map) {
    return AccountModel(
      id: map['id'] as String,
      name: map['name'] as String,
      typeIndex: map['typeIndex'] as int,
      balance: (map['balance'] as num).toDouble(),
      colorValue: map['colorValue'] as int,
      iconCodePoint: map['iconCodePoint'] as int,
      iconFontFamily: map['iconFontFamily'] as String,
      currency: map['currency'] as String?,
      isDefault: map['isDefault'] as bool,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updatedAt'] as int),
    );
  }
}

// Manual Hive TypeAdapter
class AccountModelAdapter extends TypeAdapter<AccountModel> {
  @override
  final int typeId = 2;

  @override
  AccountModel read(BinaryReader reader) {
    final map = reader.readMap();
    return AccountModel.fromMap(map);
  }

  @override
  void write(BinaryWriter writer, AccountModel obj) {
    writer.writeMap(obj.toMap());
  }
}
