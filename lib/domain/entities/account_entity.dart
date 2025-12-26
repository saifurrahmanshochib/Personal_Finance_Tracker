import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

enum AccountType { cash, bank, creditCard, wallet, savings }

class AccountEntity extends Equatable {
  final String id;
  final String name;
  final AccountType type;
  final double balance;
  final Color color;
  final IconData icon;
  final String? currency;
  final bool isDefault;
  final DateTime createdAt;
  final DateTime updatedAt;

  const AccountEntity({
    required this.id,
    required this.name,
    required this.type,
    required this.balance,
    required this.color,
    required this.icon,
    this.currency = 'USD',
    this.isDefault = false,
    required this.createdAt,
    required this.updatedAt,
  });

  AccountEntity copyWith({
    String? id,
    String? name,
    AccountType? type,
    double? balance,
    Color? color,
    IconData? icon,
    String? currency,
    bool? isDefault,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AccountEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      balance: balance ?? this.balance,
      color: color ?? this.color,
      icon: icon ?? this.icon,
      currency: currency ?? this.currency,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  String get typeLabel {
    switch (type) {
      case AccountType.cash:
        return 'Cash';
      case AccountType.bank:
        return 'Bank Account';
      case AccountType.creditCard:
        return 'Credit Card';
      case AccountType.wallet:
        return 'Digital Wallet';
      case AccountType.savings:
        return 'Savings';
    }
  }

  @override
  List<Object?> get props => [
        id,
        name,
        type,
        balance,
        color,
        icon,
        currency,
        isDefault,
        createdAt,
        updatedAt,
      ];

  // Default account
  static AccountEntity get defaultAccount => AccountEntity(
        id: 'default_cash',
        name: 'Cash',
        type: AccountType.cash,
        balance: 0.0,
        color: const Color(0xFF4CAF50),
        icon: Icons.wallet,
        currency: 'USD',
        isDefault: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
}
