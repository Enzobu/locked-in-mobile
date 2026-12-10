import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:locked_in_mobile/core/app_info/app_info.dart';
import 'package:locked_in_mobile/core/network/app_version_interceptor.dart';
import 'package:locked_in_mobile/features/app_update/domain/models/app_version.dart';
import 'package:locked_in_mobile/features/app_update/domain/models/update_policy.dart';
import 'package:locked_in_mobile/features/app_update/domain/models/update_status.dart';
import 'package:locked_in_mobile/features/app_update/domain/repositories/update_policy_repository.dart';
import 'package:locked_in_mobile/features/app_update/presentation/providers/app_update_provider.dart';
import 'package:locked_in_mobile/features/app_update/presentation/screens/force_update_screen.dart';
import 'package:locked_in_mobile/features/app_update/presentation/widgets/update_gate.dart';
import 'package:locked_in_mobile/l10n/app_localizations.dart';

class _FakeRepository implements UpdatePolicyRepository {
  _FakeRepository({this.policy, this.fails = false});

  final UpdatePolicy? policy;
  final bool fails;
  int calls = 0;

  @override
  Future<UpdatePolicy?> fetchPolicy(String platform) async {
    calls++;
    if (fails) throw Exception('network down');
    return policy;
  }
}

const _android = AppInfo(
  packageName: 'com.lockedin.mobile',
  version: '1.2.0',
  buildNumber: '10',
  platform: AppPlatform.android,
);

ProviderContainer _container({
  UpdatePolicyRepository? repository,
  AppInfo appInfo = _android,
}) {
  final container = ProviderContainer(
    overrides: [
      appInfoProvider.overrideWithValue(appInfo),
      updatePolicyRepositoryProvider.overrideWithValue(repository),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  group('updateStatusProvider', () {
    test('requires an update below the minimum version', () async {
      final container = _container(
        repository: _FakeRepository(
          policy: const UpdatePolicy(
            minimumVersion: AppVersion(1, 3),
            storeUrl: 'https://store.example/app',
          ),
        ),
      );

      final status = await container.read(updateStatusProvider.future);

      expect(status, isA<UpdateRequired>());
      expect((status as UpdateRequired).storeUrl, 'https://store.example/app');
    });

    test('does not block a supported version', () async {
      final container = _container(
        repository: _FakeRepository(
          policy: const UpdatePolicy(minimumVersion: AppVersion(1, 2)),
        ),
      );

      expect(
        await container.read(updateStatusProvider.future),
        isA<UpdateNotRequired>(),
      );
    });

    test('fails open when the remote configuration is unreachable', () async {
      final container = _container(repository: _FakeRepository(fails: true));

      expect(
        await container.read(updateStatusProvider.future),
        isA<UpdateNotRequired>(),
      );
    });

    test('is disabled without remote configuration', () async {
      final container = _container();

      expect(
        await container.read(updateStatusProvider.future),
        isA<UpdateNotRequired>(),
      );
    });

    test('blocks after a 426 answer, with the Play Store fallback', () async {
      final container = _container();
      container.read(serverRequiresUpdateProvider.notifier).state = true;

      final status = await container.read(updateStatusProvider.future);

      expect(status, isA<UpdateRequired>());
      expect(
        (status as UpdateRequired).storeUrl,
        'https://play.google.com/store/apps/details?id=com.lockedin.mobile',
      );
    });

    test('recheck fetches the policy again', () async {
      final repository = _FakeRepository();
      final container = _container(repository: repository);
      await container.read(updateStatusProvider.future);

      container.read(updateStatusProvider.notifier).recheck();
      await container.read(updateStatusProvider.future);

      expect(repository.calls, 2);
    });
  });

  group('UpdateGate', () {
    Future<void> pumpGate(WidgetTester tester, UpdatePolicy policy) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appInfoProvider.overrideWithValue(_android),
            updatePolicyRepositoryProvider.overrideWithValue(
              _FakeRepository(policy: policy),
            ),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: UpdateGate(child: Text('app')),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('shows the app when the version is supported', (tester) async {
      await pumpGate(tester, const UpdatePolicy(minimumVersion: AppVersion(1)));

      expect(find.byType(ForceUpdateScreen), findsNothing);
    });

    testWidgets('blocks the app when the version is too old', (tester) async {
      await pumpGate(tester, const UpdatePolicy(minimumVersion: AppVersion(2)));

      expect(find.byType(ForceUpdateScreen), findsOneWidget);
      expect(find.text('app'), findsNothing);
    });
  });
}
