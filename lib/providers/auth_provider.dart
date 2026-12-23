import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../models/user_account.dart';
import '../services/auth_storage.dart';

enum AuthField { name, email, password, confirmPassword }

/// Local demo account (BR-09). Credentials stay on the device and never leave
/// this provider: [UserAccount] only exposes id, name and email.
class AuthProvider extends ChangeNotifier {
  AuthProvider({AuthStorage? storage})
    : _storage = storage ?? SharedPrefsAuthStorage();

  static const int nameMaxLength = 60;
  static const int emailMaxLength = 120;
  static const int passwordMinLength = 6;
  static const int passwordMaxLength = 72;

  static const String invalidCredentialsMessage =
      'Email ou mot de passe incorrect.';

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  final AuthStorage _storage;
  final List<_LocalAccount> _accounts = [];

  bool _initialized = false;
  bool _hasSeenOnboarding = false;
  UserAccount? _currentUser;

  bool get isInitialized => _initialized;
  bool get hasSeenOnboarding => _hasSeenOnboarding;
  bool get isLoggedIn => _currentUser != null;
  UserAccount? get currentUser => _currentUser;

  /// Loads the onboarding flag, accounts and session. Never throws: on a
  /// storage failure it keeps the defaults (onboarding not seen, logged out).
  Future<void> initialize() async {
    _hasSeenOnboarding = false;
    _currentUser = null;
    _accounts.clear();
    try {
      _hasSeenOnboarding =
          await _storage.read(AuthStorageKeys.onboardingSeen) == 'true';
      _accounts.addAll(
        _decodeAccounts(await _storage.read(AuthStorageKeys.accounts)),
      );
      final sessionEmail = await _storage.read(AuthStorageKeys.sessionEmail);
      _currentUser = _findAccount(sessionEmail ?? '')?.toUserAccount();
    } catch (_) {
      _hasSeenOnboarding = false;
      _currentUser = null;
      _accounts.clear();
    }
    _initialized = true;
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    _hasSeenOnboarding = true;
    try {
      await _storage.write(AuthStorageKeys.onboardingSeen, 'true');
    } catch (_) {
      // The flag still applies for this run; it is only not remembered.
    }
    notifyListeners();
  }

  /// {} = account created and logged in. Otherwise field errors (BR-09).
  Future<Map<AuthField, String>> register({
    required String name,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    await _ensureInitialized();
    final cleanName = name.trim();
    final cleanEmail = email.trim().toLowerCase();

    final errors = <AuthField, String>{};
    final nameError = _validateName(cleanName);
    if (nameError != null) {
      errors[AuthField.name] = nameError;
    }
    final emailError = _validateEmail(cleanEmail);
    if (emailError != null) {
      errors[AuthField.email] = emailError;
    } else if (_findAccount(cleanEmail) != null) {
      errors[AuthField.email] = 'Un compte existe déjà avec cet email.';
    }
    final passwordError = _validatePassword(password);
    if (passwordError != null) {
      errors[AuthField.password] = passwordError;
    }
    if (confirmPassword != password) {
      errors[AuthField.confirmPassword] =
          'Les mots de passe ne correspondent pas.';
    }
    if (errors.isNotEmpty) {
      return errors;
    }

    final account = _LocalAccount(
      id: _newAccountId(),
      name: cleanName,
      email: cleanEmail,
      password: password,
    );
    _accounts.add(account);
    try {
      await _storage.write(AuthStorageKeys.accounts, _encodeAccounts());
      await _storage.write(AuthStorageKeys.sessionEmail, account.email);
    } catch (_) {
      _accounts.remove(account);
      return {
        AuthField.email:
            'Impossible d’enregistrer le compte sur cet appareil. Réessayez.',
      };
    }

    _currentUser = account.toUserAccount();
    notifyListeners();
    return {};
  }

  /// {} = logged in. Wrong email or password gives one generic error on the
  /// password field, so the message never reveals whether the email exists.
  Future<Map<AuthField, String>> login({
    required String email,
    required String password,
  }) async {
    await _ensureInitialized();
    final cleanEmail = email.trim().toLowerCase();

    final errors = <AuthField, String>{};
    if (cleanEmail.isEmpty) {
      errors[AuthField.email] = 'L’email est obligatoire.';
    }
    if (password.isEmpty) {
      errors[AuthField.password] = 'Le mot de passe est obligatoire.';
    }
    if (errors.isNotEmpty) {
      return errors;
    }

    final account = _findAccount(cleanEmail);
    if (account == null || account.password != password) {
      return {AuthField.password: invalidCredentialsMessage};
    }

    try {
      await _storage.write(AuthStorageKeys.sessionEmail, account.email);
    } catch (_) {
      // Logged in for this run; the session is only not remembered.
    }
    _currentUser = account.toUserAccount();
    notifyListeners();
    return {};
  }

  /// {} = name and email of the current user saved. Otherwise field errors,
  /// with the same rules as [register] (BR-09). Nothing changes on error.
  Future<Map<AuthField, String>> updateProfile({
    required String name,
    required String email,
  }) async {
    final cleanName = name.trim();
    final cleanEmail = email.trim().toLowerCase();
    final index = _accounts.indexWhere((a) => a.id == _currentUser?.id);
    if (index == -1) {
      return {AuthField.email: 'Connectez-vous pour modifier votre profil.'};
    }
    final previous = _accounts[index];

    final errors = <AuthField, String>{};
    final nameError = _validateName(cleanName);
    if (nameError != null) {
      errors[AuthField.name] = nameError;
    }
    final emailError = _validateEmail(cleanEmail);
    final sameEmail = _findAccount(cleanEmail);
    if (emailError != null) {
      errors[AuthField.email] = emailError;
    } else if (sameEmail != null && sameEmail.id != previous.id) {
      errors[AuthField.email] = 'Un compte existe déjà avec cet email.';
    }
    if (errors.isNotEmpty) {
      return errors;
    }

    final updated = _LocalAccount(
      id: previous.id,
      name: cleanName,
      email: cleanEmail,
      password: previous.password,
    );
    _accounts[index] = updated;
    try {
      await _storage.write(AuthStorageKeys.accounts, _encodeAccounts());
      await _storage.write(AuthStorageKeys.sessionEmail, updated.email);
    } catch (_) {
      _accounts[index] = previous;
      try {
        // The accounts may be saved without the session: put them back.
        await _storage.write(AuthStorageKeys.accounts, _encodeAccounts());
      } catch (_) {
        // Storage is not available at all, so nothing was saved.
      }
      return {
        AuthField.email:
            'Impossible d’enregistrer le profil sur cet appareil. Réessayez.',
      };
    }

    _currentUser = updated.toUserAccount();
    notifyListeners();
    return {};
  }

  /// Clears the session only; accounts and the onboarding flag stay.
  Future<void> logout() async {
    _currentUser = null;
    try {
      await _storage.delete(AuthStorageKeys.sessionEmail);
    } catch (_) {
      // The user is logged out for this run even if storage fails.
    }
    notifyListeners();
  }

  Future<void> _ensureInitialized() async {
    if (!_initialized) {
      await initialize();
    }
  }

  String _newAccountId() {
    final base = 'user-${DateTime.now().microsecondsSinceEpoch}';
    var id = base;
    var suffix = 0;
    while (_accounts.any((account) => account.id == id)) {
      suffix++;
      id = '$base-$suffix';
    }
    return id;
  }

  _LocalAccount? _findAccount(String email) {
    final key = email.trim().toLowerCase();
    if (key.isEmpty) {
      return null;
    }
    for (final account in _accounts) {
      if (account.email == key) {
        return account;
      }
    }
    return null;
  }

  static String? _validateName(String name) {
    if (name.isEmpty) {
      return 'Le nom est obligatoire.';
    }
    if (name.length > nameMaxLength) {
      return 'Le nom ne doit pas dépasser $nameMaxLength caractères.';
    }
    return null;
  }

  static String? _validateEmail(String email) {
    if (email.isEmpty) {
      return 'L’email est obligatoire.';
    }
    if (email.length > emailMaxLength) {
      return 'L’email ne doit pas dépasser $emailMaxLength caractères.';
    }
    if (!_emailPattern.hasMatch(email)) {
      return 'Adresse email invalide.';
    }
    return null;
  }

  static String? _validatePassword(String password) {
    if (password.length < passwordMinLength) {
      return 'Le mot de passe doit contenir au moins '
          '$passwordMinLength caractères.';
    }
    if (password.length > passwordMaxLength) {
      return 'Le mot de passe ne doit pas dépasser '
          '$passwordMaxLength caractères.';
    }
    return null;
  }

  String _encodeAccounts() {
    return jsonEncode([for (final account in _accounts) account.toJson()]);
  }

  static List<_LocalAccount> _decodeAccounts(String? raw) {
    if (raw == null || raw.isEmpty) {
      return const [];
    }
    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      return const [];
    }
    final accounts = <_LocalAccount>[];
    for (final item in decoded) {
      final account = _LocalAccount.tryParse(item);
      if (account != null) {
        accounts.add(account);
      }
    }
    return accounts;
  }
}

class _LocalAccount {
  const _LocalAccount({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
  });

  final String id;
  final String name;
  final String email;
  final String password;

  UserAccount toUserAccount() => UserAccount(id: id, name: name, email: email);

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'email': email, 'password': password};
  }

  static _LocalAccount? tryParse(Object? json) {
    if (json is! Map) {
      return null;
    }
    final id = json['id'];
    final name = json['name'];
    final email = json['email'];
    final password = json['password'];
    if (id is! String ||
        name is! String ||
        email is! String ||
        password is! String) {
      return null;
    }
    return _LocalAccount(
      id: id,
      name: name,
      email: email.toLowerCase(),
      password: password,
    );
  }
}
