import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:qode/providers/auth_provider.dart';
import 'package:qode/services/auth_storage.dart';

class _FailingStorage implements AuthStorage {
  _FailingStorage({this.failReads = true});

  final bool failReads;
  final Map<String, String> values = {};

  @override
  Future<String?> read(String key) async {
    if (failReads) {
      throw Exception('read failed');
    }
    return values[key];
  }

  @override
  Future<void> write(String key, String value) async {
    throw Exception('write failed');
  }

  @override
  Future<void> delete(String key) async {
    throw Exception('delete failed');
  }
}

Future<AuthProvider> _initialized(AuthStorage storage) async {
  final auth = AuthProvider(storage: storage);
  await auth.initialize();
  return auth;
}

Future<Map<AuthField, String>> _registerSam(AuthProvider auth) {
  return auth.register(
    name: '  Sam  ',
    email: '  Sam@Example.com ',
    password: 'secret1',
    confirmPassword: 'secret1',
  );
}

void main() {
  group('initialize', () {
    test(
      'starts logged out with onboarding not seen on a fresh device',
      () async {
        final auth = AuthProvider(storage: InMemoryAuthStorage());
        var notified = 0;
        auth.addListener(() => notified++);

        expect(auth.isInitialized, isFalse);
        await auth.initialize();

        expect(auth.isInitialized, isTrue);
        expect(auth.hasSeenOnboarding, isFalse);
        expect(auth.isLoggedIn, isFalse);
        expect(auth.currentUser, isNull);
        expect(notified, 1);
      },
    );

    test('restores the onboarding flag and the saved session', () async {
      final storage = InMemoryAuthStorage();
      final first = await _initialized(storage);
      await first.completeOnboarding();
      await _registerSam(first);

      final restarted = await _initialized(storage);

      expect(restarted.hasSeenOnboarding, isTrue);
      expect(restarted.isLoggedIn, isTrue);
      expect(restarted.currentUser?.name, 'Sam');
      expect(restarted.currentUser?.email, 'sam@example.com');
    });

    test('falls back to defaults when storage cannot be read', () async {
      final auth = await _initialized(_FailingStorage());

      expect(auth.isInitialized, isTrue);
      expect(auth.hasSeenOnboarding, isFalse);
      expect(auth.isLoggedIn, isFalse);
    });

    test('ignores corrupted account data', () async {
      final auth = await _initialized(
        InMemoryAuthStorage({
          AuthStorageKeys.accounts: 'not json',
          AuthStorageKeys.sessionEmail: 'sam@example.com',
        }),
      );

      expect(auth.isInitialized, isTrue);
      expect(auth.isLoggedIn, isFalse);
    });

    test('skips malformed accounts and keeps valid ones', () async {
      final auth = await _initialized(
        InMemoryAuthStorage({
          AuthStorageKeys.accounts: jsonEncode([
            {'id': 'broken'},
            {
              'id': 'user-1',
              'name': 'Sam',
              'email': 'sam@example.com',
              'password': 'secret1',
            },
          ]),
          AuthStorageKeys.sessionEmail: 'sam@example.com',
        }),
      );

      expect(auth.currentUser?.id, 'user-1');
    });

    test('a session pointing to a missing account stays logged out', () async {
      final auth = await _initialized(
        InMemoryAuthStorage({AuthStorageKeys.sessionEmail: 'ghost@x.io'}),
      );

      expect(auth.isLoggedIn, isFalse);
    });
  });

  group('completeOnboarding', () {
    test('persists the flag and notifies', () async {
      final storage = InMemoryAuthStorage();
      final auth = await _initialized(storage);
      var notified = 0;
      auth.addListener(() => notified++);

      await auth.completeOnboarding();

      expect(auth.hasSeenOnboarding, isTrue);
      expect(storage.values[AuthStorageKeys.onboardingSeen], 'true');
      expect(notified, 1);
    });

    test('still completes for this run when storage fails', () async {
      final auth = await _initialized(_FailingStorage(failReads: false));

      await auth.completeOnboarding();

      expect(auth.hasSeenOnboarding, isTrue);
    });
  });

  group('register', () {
    test('creates the account, logs in and persists the session', () async {
      final storage = InMemoryAuthStorage();
      final auth = await _initialized(storage);
      var notified = 0;
      auth.addListener(() => notified++);

      final errors = await _registerSam(auth);

      expect(errors, isEmpty);
      expect(auth.isLoggedIn, isTrue);
      expect(auth.currentUser?.name, 'Sam');
      expect(auth.currentUser?.email, 'sam@example.com');
      expect(auth.currentUser?.id, startsWith('user-'));
      expect(storage.values[AuthStorageKeys.sessionEmail], 'sam@example.com');
      expect(storage.values[AuthStorageKeys.accounts], contains('Sam'));
      expect(notified, 1);
    });

    test('gives a distinct id to each account', () async {
      final auth = await _initialized(InMemoryAuthStorage());
      await _registerSam(auth);
      final firstId = auth.currentUser!.id;
      await auth.logout();

      final errors = await auth.register(
        name: 'Lina',
        email: 'lina@example.com',
        password: 'secret1',
        confirmPassword: 'secret1',
      );

      expect(errors, isEmpty);
      expect(auth.currentUser!.id, isNot(firstId));
    });

    test('reports every blank field', () async {
      final auth = await _initialized(InMemoryAuthStorage());

      final errors = await auth.register(
        name: '   ',
        email: ' ',
        password: '',
        confirmPassword: '',
      );

      expect(
        errors.keys,
        containsAll([AuthField.name, AuthField.email, AuthField.password]),
      );
      expect(auth.isLoggedIn, isFalse);
    });

    test('rejects a name longer than 60 characters', () async {
      final auth = await _initialized(InMemoryAuthStorage());

      final errors = await auth.register(
        name: 'a' * 61,
        email: 'sam@example.com',
        password: 'secret1',
        confirmPassword: 'secret1',
      );

      expect(errors.keys, [AuthField.name]);
    });

    test('rejects an invalid email format', () async {
      final auth = await _initialized(InMemoryAuthStorage());

      for (final email in ['sam', 'sam@', 'sam@example', 'a b@c.d']) {
        final errors = await auth.register(
          name: 'Sam',
          email: email,
          password: 'secret1',
          confirmPassword: 'secret1',
        );
        expect(errors.keys, [AuthField.email], reason: email);
      }
    });

    test('rejects an email longer than 120 characters', () async {
      final auth = await _initialized(InMemoryAuthStorage());

      final errors = await auth.register(
        name: 'Sam',
        email: '${'a' * 115}@x.com',
        password: 'secret1',
        confirmPassword: 'secret1',
      );

      expect(errors.keys, [AuthField.email]);
    });

    test('rejects a password shorter than 6 or longer than 72', () async {
      final auth = await _initialized(InMemoryAuthStorage());

      final short = await auth.register(
        name: 'Sam',
        email: 'sam@example.com',
        password: '12345',
        confirmPassword: '12345',
      );
      final long = await auth.register(
        name: 'Sam',
        email: 'sam@example.com',
        password: 'a' * 73,
        confirmPassword: 'a' * 73,
      );

      expect(short.keys, [AuthField.password]);
      expect(long.keys, [AuthField.password]);
    });

    test('accepts passwords of exactly 6 and 72 characters', () async {
      final auth = await _initialized(InMemoryAuthStorage());

      final six = await auth.register(
        name: 'Six',
        email: 'six@example.com',
        password: '123456',
        confirmPassword: '123456',
      );
      final seventyTwo = await auth.register(
        name: 'Long',
        email: 'long@example.com',
        password: 'a' * 72,
        confirmPassword: 'a' * 72,
      );

      expect(six, isEmpty);
      expect(seventyTwo, isEmpty);
    });

    test('rejects a confirmation that does not match', () async {
      final auth = await _initialized(InMemoryAuthStorage());

      final errors = await auth.register(
        name: 'Sam',
        email: 'sam@example.com',
        password: 'secret1',
        confirmPassword: 'secret2',
      );

      expect(errors.keys, [AuthField.confirmPassword]);
      expect(auth.isLoggedIn, isFalse);
    });

    test('rejects an email already registered, ignoring case', () async {
      final storage = InMemoryAuthStorage();
      final auth = await _initialized(storage);
      await _registerSam(auth);
      await auth.logout();
      final accountsBefore = storage.values[AuthStorageKeys.accounts];

      final errors = await auth.register(
        name: 'Other',
        email: 'SAM@example.COM',
        password: 'another1',
        confirmPassword: 'another1',
      );

      expect(errors.keys, [AuthField.email]);
      expect(auth.isLoggedIn, isFalse);
      expect(storage.values[AuthStorageKeys.accounts], accountsBefore);
    });

    test('saves nothing and reports an error when storage fails', () async {
      final auth = await _initialized(_FailingStorage(failReads: false));

      final errors = await _registerSam(auth);

      expect(errors, isNotEmpty);
      expect(auth.isLoggedIn, isFalse);
    });

    test('works without an explicit initialize call', () async {
      final auth = AuthProvider(storage: InMemoryAuthStorage());

      final errors = await _registerSam(auth);

      expect(errors, isEmpty);
      expect(auth.isInitialized, isTrue);
    });
  });

  group('login', () {
    late InMemoryAuthStorage storage;
    late AuthProvider auth;

    setUp(() async {
      storage = InMemoryAuthStorage();
      auth = await _initialized(storage);
      await _registerSam(auth);
      await auth.logout();
    });

    test('logs in with trimmed, case-insensitive email', () async {
      var notified = 0;
      auth.addListener(() => notified++);

      final errors = await auth.login(
        email: '  SAM@example.com ',
        password: 'secret1',
      );

      expect(errors, isEmpty);
      expect(auth.currentUser?.email, 'sam@example.com');
      expect(storage.values[AuthStorageKeys.sessionEmail], 'sam@example.com');
      expect(notified, 1);
    });

    test('wrong password gives the generic error', () async {
      final errors = await auth.login(
        email: 'sam@example.com',
        password: 'wrong1',
      );

      expect(errors, {
        AuthField.password: AuthProvider.invalidCredentialsMessage,
      });
      expect(auth.isLoggedIn, isFalse);
    });

    test('unknown email gives the same generic error', () async {
      final errors = await auth.login(
        email: 'nobody@example.com',
        password: 'secret1',
      );

      expect(errors, {
        AuthField.password: AuthProvider.invalidCredentialsMessage,
      });
    });

    test('blank fields give field errors', () async {
      final errors = await auth.login(email: ' ', password: '');

      expect(errors.keys, containsAll([AuthField.email, AuthField.password]));
    });

    test('the password is not trimmed', () async {
      final errors = await auth.login(
        email: 'sam@example.com',
        password: ' secret1 ',
      );

      expect(errors, isNotEmpty);
    });
  });

  group('logout', () {
    test('clears the session but keeps accounts and onboarding', () async {
      final storage = InMemoryAuthStorage();
      final auth = await _initialized(storage);
      await auth.completeOnboarding();
      await _registerSam(auth);
      var notified = 0;
      auth.addListener(() => notified++);

      await auth.logout();

      expect(auth.isLoggedIn, isFalse);
      expect(notified, 1);
      expect(storage.values.containsKey(AuthStorageKeys.sessionEmail), isFalse);
      expect(storage.values[AuthStorageKeys.onboardingSeen], 'true');

      final restarted = await _initialized(storage);
      expect(restarted.isLoggedIn, isFalse);
      expect(restarted.hasSeenOnboarding, isTrue);
      expect(
        await restarted.login(email: 'sam@example.com', password: 'secret1'),
        isEmpty,
      );
    });

    test('logs out for this run even when storage fails', () async {
      final storage =
          _FailingStorage(failReads: false)
            ..values[AuthStorageKeys.accounts] = jsonEncode([
              {
                'id': 'user-1',
                'name': 'Sam',
                'email': 'sam@example.com',
                'password': 'secret1',
              },
            ])
            ..values[AuthStorageKeys.sessionEmail] = 'sam@example.com';
      final auth = await _initialized(storage);
      expect(auth.isLoggedIn, isTrue);

      await auth.logout();

      expect(auth.isLoggedIn, isFalse);
    });
  });

  test('never exposes the password in the user account', () async {
    final auth = await _initialized(InMemoryAuthStorage());
    await _registerSam(auth);

    expect(auth.currentUser?.toJson().keys, ['id', 'name', 'email']);
  });

  group('updateProfile', () {
    test('saves name and email, and keeps the session and password', () async {
      final storage = InMemoryAuthStorage();
      final auth = await _initialized(storage);
      await _registerSam(auth);
      final id = auth.currentUser!.id;

      final errors = await auth.updateProfile(
        name: '  Samira ',
        email: ' Samira@Example.com ',
      );

      expect(errors, isEmpty);
      expect(auth.currentUser!.name, 'Samira');
      expect(auth.currentUser!.email, 'samira@example.com');
      expect(auth.currentUser!.id, id);

      final restarted = await _initialized(storage);
      expect(restarted.currentUser?.name, 'Samira');
      await restarted.logout();
      expect(
        await restarted.login(email: 'sam@example.com', password: 'secret1'),
        isNotEmpty,
      );
      expect(
        await restarted.login(email: 'samira@example.com', password: 'secret1'),
        isEmpty,
      );
    });

    test('accepts a new name with the same email', () async {
      final auth = await _initialized(InMemoryAuthStorage());
      await _registerSam(auth);
      expect(
        await auth.updateProfile(name: 'Lina', email: 'SAM@example.com'),
        isEmpty,
      );
      expect(auth.currentUser!.name, 'Lina');
    });

    test('refuses invalid values and the email of another account', () async {
      final auth = await _initialized(InMemoryAuthStorage());
      await auth.register(
        name: 'Lina',
        email: 'lina@example.com',
        password: 'secret1',
        confirmPassword: 'secret1',
      );
      await _registerSam(auth);

      final invalid = await auth.updateProfile(name: ' ', email: 'sam');
      expect(invalid.keys, {AuthField.name, AuthField.email});
      final taken = await auth.updateProfile(
        name: 'Sam',
        email: 'Lina@example.com',
      );
      expect(taken.keys, {AuthField.email});
      expect(auth.currentUser!.email, 'sam@example.com');
    });

    test('refuses when nobody is logged in', () async {
      final auth = await _initialized(InMemoryAuthStorage());
      expect(
        await auth.updateProfile(name: 'Sam', email: 'sam@example.com'),
        isNotEmpty,
      );
    });

    test('changes nothing when the session cannot be saved', () async {
      final storage = _SessionFailingStorage();
      final auth = await _initialized(storage);
      await _registerSam(auth);
      storage.failSession = true;

      final errors = await auth.updateProfile(
        name: 'Samira',
        email: 'samira@example.com',
      );

      expect(errors.keys, {AuthField.email});
      expect(auth.currentUser!.email, 'sam@example.com');
      final restarted = await _initialized(storage);
      expect(restarted.currentUser?.email, 'sam@example.com');
    });
  });
}

class _SessionFailingStorage extends InMemoryAuthStorage {
  bool failSession = false;

  @override
  Future<void> write(String key, String value) {
    if (failSession && key == AuthStorageKeys.sessionEmail) {
      throw Exception('write failed');
    }
    return super.write(key, value);
  }
}
