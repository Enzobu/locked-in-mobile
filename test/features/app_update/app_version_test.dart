import 'package:flutter_test/flutter_test.dart';
import 'package:locked_in_mobile/features/app_update/data/dtos/update_policy_dto.dart';
import 'package:locked_in_mobile/features/app_update/domain/models/app_version.dart';

void main() {
  group('AppVersion', () {
    test('parses versions, ignoring build and pre-release suffixes', () {
      expect(AppVersion.tryParse('1.2.3'), const AppVersion(1, 2, 3));
      expect(AppVersion.tryParse('1.2.3+45'), const AppVersion(1, 2, 3));
      expect(AppVersion.tryParse('2.0.0-beta'), const AppVersion(2));
      expect(AppVersion.tryParse('1.2'), const AppVersion(1, 2));
    });

    test('rejects invalid versions', () {
      expect(AppVersion.tryParse(''), isNull);
      expect(AppVersion.tryParse('abc'), isNull);
      expect(AppVersion.tryParse('1.2.3.4'), isNull);
      expect(AppVersion.tryParse('1.-2'), isNull);
    });

    test('compares numerically, not alphabetically', () {
      expect(const AppVersion(1, 9) < const AppVersion(1, 10), isTrue);
      expect(const AppVersion(1, 10) < const AppVersion(1, 9), isFalse);
      expect(const AppVersion(2) < const AppVersion(1, 99, 99), isFalse);
      expect(const AppVersion(1, 0, 1) < const AppVersion(1, 0, 1), isFalse);
    });
  });

  group('UpdatePolicyDto', () {
    const json = {
      'minimum_version': {'android': '1.2.0', 'ios': '1.1.0'},
      'store_url': {'android': 'https://play.example/app'},
    };

    test('reads the policy of one platform', () {
      final android = UpdatePolicyDto.fromJson(json, 'android')!.toDomain();
      expect(android.minimumVersion, const AppVersion(1, 2));
      expect(android.storeUrl, 'https://play.example/app');

      final ios = UpdatePolicyDto.fromJson(json, 'ios')!.toDomain();
      expect(ios.minimumVersion, const AppVersion(1, 1));
      expect(ios.storeUrl, isNull);
    });

    test('returns null for an absent platform or a malformed document', () {
      expect(UpdatePolicyDto.fromJson(json, 'web'), isNull);
      expect(
        UpdatePolicyDto.fromJson(const {'minimum_version': '1.0'}, 'ios'),
        isNull,
      );
    });

    test('requires an update only below the minimum', () {
      final policy = UpdatePolicyDto.fromJson(json, 'android')!.toDomain();
      expect(policy.requiresUpdate(const AppVersion(1, 1, 9)), isTrue);
      expect(policy.requiresUpdate(const AppVersion(1, 2)), isFalse);
      expect(policy.requiresUpdate(const AppVersion(2)), isFalse);
    });
  });
}
