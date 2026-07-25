/// Tax regime of a company — drives the billing/tax card on the company home.
enum TaxRegime {
  none,
  mei,
  simples;

  static TaxRegime fromName(String? raw) => switch (raw) {
        'mei' => TaxRegime.mei,
        'simples' => TaxRegime.simples,
        _ => TaxRegime.none,
      };
}

/// A company (business) whose books are shared with its members. Isolated from
/// personal data — see `supabase/migrations/0030_companies.sql`.
class Company {
  const Company({
    required this.id,
    required this.ownerId,
    required this.name,
    this.cnpj,
    this.taxRegime = TaxRegime.none,
  });

  final String id;
  final String ownerId;
  final String name;
  final String? cnpj;
  final TaxRegime taxRegime;

  factory Company.fromMap(Map<String, dynamic> map) {
    return Company(
      id: map['id'] as String,
      ownerId: map['owner_id'] as String,
      name: (map['name'] as String?) ?? '',
      cnpj: map['cnpj'] as String?,
      taxRegime: TaxRegime.fromName(map['tax_regime'] as String?),
    );
  }

  /// Row for insert; `owner_id` must be the signed-in user (RLS `with check`).
  static Map<String, dynamic> insertMap({
    required String ownerId,
    required String name,
    String? cnpj,
    TaxRegime taxRegime = TaxRegime.none,
  }) {
    return {
      'owner_id': ownerId,
      'name': name,
      if (cnpj != null && cnpj.isNotEmpty) 'cnpj': cnpj,
      'tax_regime': taxRegime.name,
    };
  }

  Company copyWith({String? name, String? cnpj, TaxRegime? taxRegime}) {
    return Company(
      id: id,
      ownerId: ownerId,
      name: name ?? this.name,
      cnpj: cnpj ?? this.cnpj,
      taxRegime: taxRegime ?? this.taxRegime,
    );
  }
}
