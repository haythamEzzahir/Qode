import 'package:flutter/foundation.dart';

import '../models/user_account.dart';
import '../services/auth_storage.dart';

enum AuthField { name, email, password, confirmPassword }

class AuthProvider extends ChangeNotifier {
  AuthProvider({this.storage});

  final AuthStorage? storage;

  bool _initialized = false;
  bool _hasSeenOnboarding = false;
  UserAccount? _currentUser;

  bool get isInitialized => _initialized;
  bool get hasSeenOnboarding => _hasSeenOnboarding;
  bool get isLoggedIn => _currentUser != null;
  UserAccount? get currentUser => _currentUser;

  Future<void> initialize() async {
    _initialized = true;
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    _hasSeenOnboarding = true;
    notifyListeners();
  }

  Future<Map<AuthField, String>> register({
    required String name,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    return <AuthField, String>{};
  }

  Future<Map<AuthField, String>> login({
    required String email,
    required String password,
  }) async {
    return <AuthField, String>{};
  }

  Future<void> logout() async {
    _currentUser = null;
    notifyListeners();
  }
}
