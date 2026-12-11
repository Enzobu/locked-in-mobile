import 'package:flutter_test/flutter_test.dart';
import 'package:locked_in_mobile/core/dtos/customer_dto.dart';

void main() {
  final json = {
    'id': 1,
    'email': 'jean.dupont@email.com',
    'firstname': 'Jean',
    'lastname': 'Dupont',
    'birth_date': '1995-06-15T00:00:00.000',
    'addresses': [
      {
        'id': 16,
        'number': '22',
        'city': 'Paris',
        'country': 'France',
        'street': 'Rue du Faubourg Saint-Honoré',
        'complement': 'Apt 4B',
      },
    ],
    'roles': ['ROLE_CUSTOMER'],
    'created_at': '2025-01-10T08:00:00.000',
    'updated_at': '2026-02-15T10:30:00.000',
  };

  group('CustomerDto', () {
    test('fromJson creates correct DTO', () {
      final dto = CustomerDto.fromJson(json);

      expect(dto.id, 1);
      expect(dto.email, 'jean.dupont@email.com');
      expect(dto.firstname, 'Jean');
      expect(dto.lastname, 'Dupont');
      expect(dto.birthDate, DateTime.parse('1995-06-15T00:00:00.000'));
      expect(dto.addresses.first.city, 'Paris');
    });

    test('round-trip serialization preserves data', () {
      final dto = CustomerDto.fromJson(json);
      final serialized = dto.toJson();
      final restored = CustomerDto.fromJson(serialized);

      expect(restored.id, dto.id);
      expect(restored.email, dto.email);
      expect(restored.firstname, dto.firstname);
      expect(restored.lastname, dto.lastname);
      expect(restored.birthDate, dto.birthDate);
      expect(restored.addresses.first.id, dto.addresses.first.id);
    });

    test('toDomain creates correct domain model', () {
      final dto = CustomerDto.fromJson(json);
      final domain = dto.toDomain();

      expect(domain.id, dto.id);
      expect(domain.email, dto.email);
      expect(domain.fullName, 'Jean Dupont');
    });

    test('fromDomain creates correct DTO', () {
      final dto = CustomerDto.fromJson(json);
      final domain = dto.toDomain();
      final restored = CustomerDto.fromDomain(domain);

      expect(restored.id, dto.id);
      expect(restored.email, dto.email);
    });

    test('reads the backend profile fields and tolerates no birth date', () {
      final dto = CustomerDto.fromJson({
        'id': 2,
        'email': 'jean@example.com',
        'pendingEmail': 'new@example.com',
        'firstname': 'Jean',
        'lastname': 'Dupont',
        'birthDate': null,
        'phone': '+33612345678',
        'locale': 'de',
        'roles': ['ROLE_CUSTOMER'],
        'addresses': <dynamic>[],
        'createdAt': '2026-01-01T00:00:00+00:00',
        'updatedAt': '2026-01-02T00:00:00+00:00',
      });

      final customer = dto.toDomain();
      expect(customer.birthDate, isNull);
      expect(customer.pendingEmail, 'new@example.com');
      expect(customer.hasPendingEmail, isTrue);
      expect(customer.locale, 'de');
      expect(customer.phone, '+33612345678');
      expect(CustomerDto.fromDomain(customer).toJson()['birthDate'], isNull);
    });
  });
}
