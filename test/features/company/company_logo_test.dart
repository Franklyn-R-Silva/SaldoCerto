// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/core/formatting/formatters.dart';
import 'package:saldocerto/features/company/domain/company_logos.dart';
import 'package:saldocerto/features/company/domain/models/company.dart';

void main() {
  group('CompanyLogos', () {
    test('ships exactly ten presets, each with a colour', () {
      expect(CompanyLogos.all.length, 10);
      for (final key in CompanyLogos.keys) {
        expect(CompanyLogos.colors.containsKey(key), isTrue,
            reason: 'preset "$key" has no colour');
      }
    });

    test('resolves an unknown or null key to the neutral badge', () {
      // A row written by a newer version must not render as a blank.
      final fallback = CompanyLogos.resolve('does-not-exist');
      expect(CompanyLogos.resolve(null), fallback);
      expect(CompanyLogos.resolve(''), fallback);
      expect(CompanyLogos.resolve('store'), isNot(fallback));
    });

    test('colorOf falls back instead of throwing', () {
      expect(CompanyLogos.colorOf('nope'), 0xFF1E8E5A);
      expect(CompanyLogos.colorOf('tech'), 0xFF7C3AED);
    });
  });

  group('Formatters.cnpj', () {
    test('masks 14 digits typed with or without punctuation', () {
      expect(Formatters.cnpj('12345678000190'), '12.345.678/0001-90');
      expect(Formatters.cnpj('12.345.678/0001-90'), '12.345.678/0001-90');
    });

    test('returns anything that is not 14 digits unchanged', () {
      // Half-typed or foreign identifiers must not be mangled into a mask that
      // looks authoritative but is wrong.
      expect(Formatters.cnpj('123'), '123');
      expect(Formatters.cnpj(' 1234567800019012 '), '1234567800019012');
      expect(Formatters.cnpj(''), '');
    });
  });

  group('Formatters.phone', () {
    test('masks mobile and landline numbers', () {
      expect(Formatters.phone('11987654321'), '(11) 98765-4321');
      expect(Formatters.phone('1134567890'), '(11) 3456-7890');
    });

    test('returns other digit counts unchanged', () {
      expect(Formatters.phone('123'), '123');
    });
  });

  group('Company identity', () {
    Company parse(Map<String, dynamic> extra) => Company.fromMap({
          'id': 'c1',
          'owner_id': 'u1',
          'name': 'Acme Ltda',
          ...extra,
        });

    test('reads the migration 0039 columns', () {
      final company = parse({
        'logo_url': 'https://x/storage/v1/object/public/company-logos/c1/a.jpg',
        'logo_icon': 'agro',
        'logo_color': 4284935693,
        'email': 'contact@example.com',
        'phone': '11987654321',
      });
      expect(company.logoUrl, endsWith('/c1/a.jpg'));
      expect(company.logoIcon, 'agro');
      expect(company.logoColor, 4284935693);
      expect(company.email, 'contact@example.com');
      expect(company.phone, '11987654321');
    });

    test('tolerates a row from before the migration', () {
      final company = parse({});
      expect(company.logoUrl, isNull);
      expect(company.logoIcon, isNull);
      expect(company.logoColor, isNull);
      expect(company.hasLogo, isFalse);
    });

    test('hasLogo is true for either a photo or a preset', () {
      expect(parse({'logo_icon': 'store'}).hasLogo, isTrue);
      expect(parse({'logo_url': 'https://x/y.jpg'}).hasLogo, isTrue);
      // Empty strings are "no logo", not a logo with a blank value.
      expect(parse({'logo_icon': '', 'logo_url': ''}).hasLogo, isFalse);
    });
  });
}
