// Project imports:
import 'transaction.dart';

/// A saved transaction "favorite": everything needed to log a recurring entry in
/// one tap (type, amount, description, category, account, tags). Stored locally
/// as JSON — not synced across devices.
class TxTemplate {
  const TxTemplate({
    required this.id,
    required this.label,
    required this.type,
    required this.amount,
    required this.description,
    this.categoryId,
    this.accountId,
    this.tags = const [],
  });

  final String id;
  final String label;
  final TxType type;
  final double amount;
  final String description;
  final String? categoryId;
  final String? accountId;
  final List<String> tags;

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'type': type.name,
        'amount': amount,
        'description': description,
        'categoryId': categoryId,
        'accountId': accountId,
        'tags': tags,
      };

  factory TxTemplate.fromJson(Map<String, dynamic> m) => TxTemplate(
        id: m['id'] as String,
        label: (m['label'] as String?) ?? '',
        type: TxType.fromString(m['type'] as String?),
        amount: (m['amount'] as num?)?.toDouble() ?? 0,
        description: (m['description'] as String?) ?? '',
        categoryId: m['categoryId'] as String?,
        accountId: m['accountId'] as String?,
        tags: (m['tags'] as List?)?.cast<String>() ?? const [],
      );
}
