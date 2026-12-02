import 'package:between_us/data/models/user_model.dart';
import 'package:between_us/features/notifications/data/push_messaging_service.dart';
import 'package:between_us/providers/auth_provider.dart';
import 'package:between_us/providers/notifications_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/screen_harness.dart';

/// Minimal fake: only `registerDeviceTokenIfSupported` is used by the provider.
class _FakePush implements PushMessagingService {
  final List<String?> registeredFor = [];

  @override
  Future<String?> registerDeviceTokenIfSupported(String? userId) async {
    registeredFor.add(userId);
    return 'fake-token';
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test(
    'FCM token registration waits for the profile row (device_tokens FK) '
    'and runs once it exists',
    () async {
      final push = _FakePush();
      var profileExists = false;
      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(FakeAuthRepo()),
          pushMessagingServiceProvider.overrideWithValue(push),
          currentProfileProvider.overrideWith(
            (ref) async => profileExists
                ? const UserProfile(
                    id: 'u1',
                    displayName: 'x',
                    avatarType: AvatarType.girl,
                  )
                : null,
          ),
        ],
      );
      addTearDown(container.dispose);

      // Right after sign-up there is no profile row yet: must NOT register.
      expect(await container.read(deviceTokenProvider.future), isNull);
      expect(push.registeredFor, isEmpty);

      // Onboarding saves the profile and invalidates the profile provider.
      profileExists = true;
      container.invalidate(currentProfileProvider);
      expect(await container.read(deviceTokenProvider.future), 'fake-token');
      expect(push.registeredFor, ['u1']);
    },
  );
}
