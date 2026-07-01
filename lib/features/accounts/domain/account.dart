// Flutter imports:
import 'package:flutter/material.dart';

enum AccountType {
  checking,
  savings,
  cash,
  creditCard;

  static AccountType fromString(String? value) {
    switch (value) {
      case 'savings':
        return AccountType.savings;
      case 'cash':
        return AccountType.cash;
      case 'credit_card':
        return AccountType.creditCard;
      default:
        return AccountType.checking;
    }
  }

  String get dbValue => switch (this) {
        AccountType.checking => 'checking',
        AccountType.savings => 'savings',
        AccountType.cash => 'cash',
        AccountType.creditCard => 'credit_card',
      };

  String get label => switch (this) {
        AccountType.checking => 'Conta corrente',
        AccountType.savings => 'Poupança',
        AccountType.cash => 'Dinheiro',
        AccountType.creditCard => 'Cartão de crédito',
      };

  IconData get icon => switch (this) {
        AccountType.checking => Icons.account_balance_outlined,
        AccountType.savings => Icons.savings_outlined,
        AccountType.cash => Icons.payments_outlined,
        AccountType.creditCard => Icons.credit_card,
      };
}

/// A wallet: checking, savings, cash, or a credit card (with limit + cycle).
class Account {
  const Account({
    required this.id,
    required this.name,
    required this.type,
    required this.colorValue,
    this.creditLimit,
    this.closingDay,
    this.dueDay,
  });

  final String id;
  final String name;
  final AccountType type;
  final int colorValue;
  final double? creditLimit; // credit card
  final int? closingDay; // credit card
  final int? dueDay; // credit card

  bool get isCard => type == AccountType.creditCard;

  factory Account.fromMap(Map<String, dynamic> map) {
    return Account(
      id: map['id'] as String,
      name: map['name'] as String,
      type: AccountType.fromString(map['type'] as String?),
      colorValue: (map['color'] as num?)?.toInt() ?? 0xFF1E8E5A,
      creditLimit: (map['credit_limit'] as num?)?.toDouble(),
      closingDay: (map['closing_day'] as num?)?.toInt(),
      dueDay: (map['due_day'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> _fields() => {
        'name': name,
        'type': type.dbValue,
        'color': colorValue,
        'credit_limit': isCard ? creditLimit : null,
        'closing_day': isCard ? closingDay : null,
        'due_day': isCard ? dueDay : null,
      };

  Map<String, dynamic> toInsert(String userId) => {
        'user_id': userId,
        ..._fields(),
      };

  Map<String, dynamic> toUpdate() => _fields();

  Account copyWith({
    String? name,
    AccountType? type,
    int? colorValue,
    double? creditLimit,
    int? closingDay,
    int? dueDay,
  }) {
    return Account(
      id: id,
      name: name ?? this.name,
      type: type ?? this.type,
      colorValue: colorValue ?? this.colorValue,
      creditLimit: creditLimit ?? this.creditLimit,
      closingDay: closingDay ?? this.closingDay,
      dueDay: dueDay ?? this.dueDay,
    );
  }
}
