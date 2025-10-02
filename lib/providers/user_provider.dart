import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/user.dart';
import '../services/api_service.dart';

class UserProvider extends ChangeNotifier {
  User? _user;

  User? get user => _user;

  Future<void> loadUser() async {
    final userBox = Hive.box<User>('userBox');
    _user = userBox.get('currentUser');
    debugPrint('Loaded user from userBox: ${_user?.toJson()}');
    notifyListeners();
  }

  Future<void> setUser(User user) async {
    try {
      _user = user;
      final userBox = Hive.box<User>('userBox');
      await userBox.put('currentUser', user);
      debugPrint('Set user: ${user.toJson()}');
      notifyListeners();
    } catch (e) {
      debugPrint('Set user error: $e');
      throw Exception('Failed to set user: $e');
    }
  }

  Future<void> login(String name, String password, String role) async {
    try {
      final users = await ApiService().getUsersByName(name, password);
      if (users.isNotEmpty && users[0].role == role) {
        _user = users[0];
        final userBox = Hive.box<User>('userBox');
        await userBox.put('currentUser', _user!);
        debugPrint('Logged in user: ${_user!.toJson()}');
        notifyListeners();
      } else {
        throw Exception('Invalid credentials or role');
      }
    } catch (e) {
      debugPrint('Login error: $e');
      throw Exception('Login failed: $e');
    }
  }

  Future<void> createUser(String name, String password, String role) async {
    try {
      final user = await ApiService().createUser(name, role, password);
      _user = user;
      final userBox = Hive.box<User>('userBox');
      await userBox.put('currentUser', user);
      debugPrint('Created user: ${user.toJson()}');
      notifyListeners();
    } catch (e) {
      debugPrint('Create user error: $e');
      throw Exception('User creation failed: $e');
    }
  }

  Future<void> logout() async {
    _user = null;
    final userBox = Hive.box<User>('userBox');
    await userBox.delete('currentUser');
    debugPrint('Logged out, cleared userBox');
    notifyListeners();
  }
}