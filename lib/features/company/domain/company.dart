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
    this.cnae,
    this.taxRegime = TaxRegime.none,
    this.logoUrl,
    this.logoIcon,
    this.logoColor,
    this.email,
    this.phone,
  });

  final String id;
  final String ownerId;
  final String name;
  final String? cnpj;

  /// CNAE (main economic activity code); added in migration 0035, nullable.
  final String? cnae;
  final TaxRegime taxRegime;

  /// Public URL of the uploaded logo in the `company-logos` bucket (migration
  /// 0039). Takes precedence over [logoIcon] when set.
  final String? logoUrl;

  /// Key of a built-in preset logo (`CompanyLogos.all`) — a stable string, not
  /// an icon codepoint. Used when no photo was uploaded.
  final String? logoIcon;

  /// ARGB colour of the preset logo, like `company_categories.color`.
  final int? logoColor;

  /// The COMPANY's contact e-mail — unrelated to the signed-in user's e-mail.
  final String? email;
  final String? phone;

  /// True when the company has a visual identity of its own (photo or preset);
  /// otherwise the UI falls back to the initials of [name].
  bool get hasLogo =>
      (logoUrl?.isNotEmpty ?? false) || (logoIcon?.isNotEmpty ?? false);

  factory Company.fromMap(Map<String, dynamic> map) {
    return Company(
      id: map['id'] as String,
      ownerId: map['owner_id'] as String,
      name: (map['name'] as String?) ?? '',
      cnpj: map['cnpj'] as String?,
      cnae: map['cnae'] as String?,
      taxRegime: TaxRegime.fromName(map['tax_regime'] as String?),
      logoUrl: map['logo_url'] as String?,
      logoIcon: map['logo_icon'] as String?,
      logoColor: (map['logo_color'] as num?)?.toInt(),
      email: map['email'] as String?,
      phone: map['phone'] as String?,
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

  Company copyWith({
    String? name,
    String? cnpj,
    String? cnae,
    TaxRegime? taxRegime,
    String? logoUrl,
    String? logoIcon,
    int? logoColor,
    String? email,
    String? phone,
  }) {
    return Company(
      id: id,
      ownerId: ownerId,
      name: name ?? this.name,
      cnpj: cnpj ?? this.cnpj,
      cnae: cnae ?? this.cnae,
      taxRegime: taxRegime ?? this.taxRegime,
      logoUrl: logoUrl ?? this.logoUrl,
      logoIcon: logoIcon ?? this.logoIcon,
      logoColor: logoColor ?? this.logoColor,
      email: email ?? this.email,
      phone: phone ?? this.phone,
    );
  }
}
