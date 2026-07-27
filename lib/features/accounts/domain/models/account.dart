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

  IconData get icon => switch (this) {
        AccountType.checking => Icons.account_balance_outlined,
        AccountType.savings => Icons.savings_outlined,
        AccountType.cash => Icons.payments_outlined,
        AccountType.creditCard => Icons.credit_card,
      };
}

/// Optional wallet icons the user can pick. The DB default `'wallet'` (and any
/// unknown key) is treated as "no explicit choice" → the type's icon is used,
/// so existing accounts keep their smart type-based icon.
class AccountIcons {
  const AccountIcons._();

  static const Map<String, IconData> all = {
    'wallet2': Icons.account_balance_wallet_outlined,
    'bank': Icons.account_balance_outlined,
    'card': Icons.credit_card,
    'cash': Icons.payments_outlined,
    'savings': Icons.savings_outlined,
    'money': Icons.attach_money_rounded,
    'shopping': Icons.shopping_bag_outlined,
    'star': Icons.star_outline_rounded,
  };
}

/// A wallet: checking, savings, cash, or a credit card (with limit + cycle).
class Account {
  const Account({
    required this.id,
    required this.name,
    required this.type,
    required this.colorValue,
    this.iconKey,
    this.openingBalance = 0,
    this.creditLimit,
    this.closingDay,
    this.dueDay,
  });

  final String id;
  final String name;
  final AccountType type;
  final int colorValue;
  final String? iconKey; // optional user-picked icon; null → type icon
  final double openingBalance; // wallet starting balance (cards keep 0)
  final double? creditLimit; // credit card
  final int? closingDay; // credit card
  final int? dueDay; // credit card

  bool get isCard => type == AccountType.creditCard;

  /// The icon to display: the user's pick when set, otherwise the type's icon.
  IconData get iconData {
    final key = iconKey;
    if (key != null && AccountIcons.all.containsKey(key)) {
      return AccountIcons.all[key]!;
    }
    return type.icon;
  }

  factory Account.fromMap(Map<String, dynamic> map) {
    return Account(
      id: map['id'] as String,
      name: map['name'] as String,
      type: AccountType.fromString(map['type'] as String?),
      colorValue: (map['color'] as num?)?.toInt() ?? 0xFF1E8E5A,
      iconKey: map['icon'] as String?,
      openingBalance: (map['opening_balance'] as num?)?.toDouble() ?? 0,
      creditLimit: (map['credit_limit'] as num?)?.toDouble(),
      closingDay: (map['closing_day'] as num?)?.toInt(),
      dueDay: (map['due_day'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> _fields() => {
        'name': name,
        'type': type.dbValue,
        'color': colorValue,
        // Column is NOT NULL default 'wallet'; store the default sentinel when
        // the user hasn't picked a specific icon.
        'icon': iconKey ?? 'wallet',
        // Cards track a running invoice, not a wallet balance.
        'opening_balance': isCard ? 0 : openingBalance,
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
    String? iconKey,
    double? openingBalance,
    double? creditLimit,
    int? closingDay,
    int? dueDay,
  }) {
    return Account(
      id: id,
      name: name ?? this.name,
      type: type ?? this.type,
      colorValue: colorValue ?? this.colorValue,
      iconKey: iconKey ?? this.iconKey,
      openingBalance: openingBalance ?? this.openingBalance,
      creditLimit: creditLimit ?? this.creditLimit,
      closingDay: closingDay ?? this.closingDay,
      dueDay: dueDay ?? this.dueDay,
    );
  }
}
