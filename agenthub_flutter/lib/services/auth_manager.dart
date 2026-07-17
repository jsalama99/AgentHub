import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../models/user.dart';

enum UserRole { hiring, developer }

extension UserRoleStorage on UserRole {
  String get raw => switch (this) {
        UserRole.hiring => 'hiring',
        UserRole.developer => 'developer',
      };

  static UserRole? fromRaw(String? v) => switch (v) {
        'hiring' => UserRole.hiring,
        'developer' => UserRole.developer,
        _ => null,
      };
}

class AuthException implements Exception {
  AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Mirrors [AuthenticationManager] from the iOS app, with a local account
/// registry so sign-up creates real accounts and sign-in verifies them.
class AuthManager extends ChangeNotifier {
  AuthManager() {
    _load();
  }

  static const _userKey = 'currentUser';
  static const _roleKey = 'selectedRole';
  static const _accountsKey = 'registeredAccounts';

  final _uuid = const Uuid();
  final _random = Random.secure();

  AppUser? currentUser;
  bool isAuthenticated = false;
  bool isLoading = false;
  UserRole? selectedRole;

  bool get hasSelectedRole => selectedRole != null;

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(_userKey);
    if (userJson != null) {
      try {
        currentUser = AppUser.fromJson(jsonDecode(userJson) as Map<String, dynamic>);
        isAuthenticated = true;
      } catch (_) {}
    }
    selectedRole = UserRoleStorage.fromRaw(prefs.getString(_roleKey));
    notifyListeners();
  }

  Future<void> selectRole(UserRole role) async {
    selectedRole = role;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_roleKey, role.raw);
    notifyListeners();
  }

  Future<void> switchRole() async {
    if (selectedRole == UserRole.hiring) {
      await selectRole(UserRole.developer);
    } else if (selectedRole == UserRole.developer) {
      await selectRole(UserRole.hiring);
    }
  }

  Future<void> signIn(String email, String password) async {
    isLoading = true;
    notifyListeners();
    try {
      final accounts = await _loadAccounts();
      final account = accounts[email.trim().toLowerCase()];
      if (account == null ||
          _hashPassword(password, account['salt'] as String) != account['hash']) {
        throw AuthException('Invalid email or password.');
      }

      final user = AppUser.fromJson(account['user'] as Map<String, dynamic>);
      currentUser = user;
      isAuthenticated = true;
      await _saveUser(user);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String name,
    required UserType userType,
  }) async {
    isLoading = true;
    notifyListeners();
    try {
      final normalizedEmail = email.trim().toLowerCase();
      if (!_isValidEmail(normalizedEmail)) {
        throw AuthException('Please enter a valid email address.');
      }
      if (password.length < 8) {
        throw AuthException('Password must be at least 8 characters.');
      }

      final accounts = await _loadAccounts();
      if (accounts.containsKey(normalizedEmail)) {
        throw AuthException('An account with this email already exists. Try signing in.');
      }

      final user = AppUser(
        id: _uuid.v4(),
        email: normalizedEmail,
        name: name,
        userType: userType,
        createdAt: DateTime.now(),
      );

      final salt = _generateSalt();
      accounts[normalizedEmail] = {
        'salt': salt,
        'hash': _hashPassword(password, salt),
        'user': user.toJson(),
      };
      await _saveAccounts(accounts);

      currentUser = user;
      isAuthenticated = true;
      await _saveUser(user);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    currentUser = null;
    isAuthenticated = false;
    selectedRole = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
    await prefs.remove(_roleKey);
    notifyListeners();
  }

  Future<void> _saveUser(AppUser user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(user.toJson()));
  }

  Future<Map<String, dynamic>> _loadAccounts() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_accountsKey);
    if (raw == null) return {};
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }

  Future<void> _saveAccounts(Map<String, dynamic> accounts) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_accountsKey, jsonEncode(accounts));
  }

  String _generateSalt() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    return base64Encode(bytes);
  }

  String _hashPassword(String password, String salt) {
    return sha256.convert(utf8.encode('$salt$password')).toString();
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
  }
}
