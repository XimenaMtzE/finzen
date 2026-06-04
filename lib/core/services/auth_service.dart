import 'dart:math';

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../models/user_model.dart';
import 'settings_service.dart';

class AuthService {
  static final ValueNotifier<UserModel?> currentUserNotifier = ValueNotifier(
    null,
  );

  static Box<UserModel> get _usersBox => Hive.box<UserModel>('users');
  static Box get _sessionBox => Hive.box('session');

  static UserModel? get currentUser => currentUserNotifier.value;

  static bool get isLoggedIn => currentUser != null;

  static Future<void> init() async {
    final currentUserId = _sessionBox.get('current_user_id') as String?;
    if (currentUserId != null) {
      currentUserNotifier.value = _findUserById(currentUserId);
      await SettingsService.syncFromAuth(currentUserNotifier.value);
    }
  }

  static UserModel? _findUserById(String id) {
    for (final user in _usersBox.values) {
      if (user.id == id) return user;
    }
    return null;
  }

  static UserModel? _findUserByEmail(String email) {
    for (final user in _usersBox.values) {
      if (user.email.toLowerCase() == email.toLowerCase()) return user;
    }
    return null;
  }

  static Future<String?> register({
    required String name,
    required String email,
    required String password,
    required String currency,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();

    if (_usersBox.values.any(
      (user) => user.email.toLowerCase() == normalizedEmail,
    )) {
      return 'Ya existe una cuenta con ese correo electrónico.';
    }

    final user = UserModel(
      id: _generateUserId(),
      name: name.trim(),
      email: normalizedEmail,
      password: password,
      currency: currency.trim().isEmpty ? '\$' : currency.trim(),
      createdAt: DateTime.now(),
    );

    await _usersBox.add(user);
    await _saveSession(user.id);
    currentUserNotifier.value = user;
    await SettingsService.syncFromAuth(user);

    return null;
  }

  static Future<String?> login({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final user = _findUserByEmail(normalizedEmail);

    if (user == null) {
      return 'No existe ninguna cuenta con ese correo.';
    }

    if (user.password != password) {
      return 'Contraseña incorrecta.';
    }

    await _saveSession(user.id);
    currentUserNotifier.value = user;
    await SettingsService.syncFromAuth(user);
    return null;
  }

  static Future<void> logout() async {
    await _clearSession();
    currentUserNotifier.value = null;
    await SettingsService.syncFromAuth(null);
  }

  static Future<void> _saveSession(String userId) async {
    await _sessionBox.put('current_user_id', userId);
  }

  static Future<void> _clearSession() async {
    await _sessionBox.delete('current_user_id');
  }

  static Future<String?> updateProfile({
    required String userId,
    required String name,
    required String email,
    required String currency,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final existingUser = _findUserByEmail(normalizedEmail);

    if (existingUser != null && existingUser.id != userId) {
      return 'El correo ya está asociado a otra cuenta.';
    }

    final current = _findUserById(userId);
    if (current == null) {
      return 'Usuario no encontrado.';
    }

    final updatedUser = UserModel(
      id: current.id,
      name: name.trim(),
      email: normalizedEmail,
      password: current.password,
      currency: currency.trim().isEmpty ? '\$' : currency.trim(),
      createdAt: current.createdAt,
    );

    final key = _usersBox.keys.firstWhere(
      (key) => _usersBox.get(key)?.id == current.id,
      orElse: () => null,
    );

    if (key != null) {
      await _usersBox.put(key, updatedUser);
      if (currentUser?.id == updatedUser.id) {
        currentUserNotifier.value = updatedUser;
        await SettingsService.syncFromAuth(updatedUser);
      }
    }

    return null;
  }

  static Future<String?> updatePassword({
    required String userId,
    required String currentPassword,
    required String newPassword,
  }) async {
    final current = _findUserById(userId);
    if (current == null) {
      return 'Usuario no encontrado.';
    }

    if (current.password != currentPassword) {
      return 'La contraseña actual no coincide.';
    }

    final updatedUser = UserModel(
      id: current.id,
      name: current.name,
      email: current.email,
      password: newPassword,
      currency: current.currency,
      createdAt: current.createdAt,
    );

    final key = _usersBox.keys.firstWhere(
      (key) => _usersBox.get(key)?.id == current.id,
      orElse: () => null,
    );

    if (key != null) {
      await _usersBox.put(key, updatedUser);
      if (currentUser?.id == updatedUser.id) {
        currentUserNotifier.value = updatedUser;
        await SettingsService.syncFromAuth(updatedUser);
      }
    }

    return null;
  }

  static String _generateUserId() {
    final timestamp = DateTime.now().microsecondsSinceEpoch;
    final random = Random().nextInt(9999).toString().padLeft(4, '0');
    return 'user_$timestamp$random';
  }
}
