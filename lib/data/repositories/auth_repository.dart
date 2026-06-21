import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import '../../core/database/database_helper.dart';
import '../../core/utils/password_hasher.dart';
import '../models/user_model.dart';

class AuthRepository {
  static const _userIdKey = 'pm_user_id';
  static const _userNameKey = 'pm_user_name';
  static const _userEmailKey = 'pm_user_email';
  static const _loggedInKey = 'pm_logged_in';

  Future<Database> get _db => DatabaseHelper.instance.database;

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    if (password.length < 6) {
      return {'success': false, 'messageKey': 'passwordMinLength'};
    }

    final db = await _db;
    final normalizedEmail = email.toLowerCase().trim();

    final existing = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [normalizedEmail],
    );
    if (existing.isNotEmpty) {
      return {'success': false, 'messageKey': 'emailExists'};
    }

    final userId = await db.insert('users', {
      'name': name.trim(),
      'email': normalizedEmail,
      'password': PasswordHasher.hash(password),
    });

    final studentCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM student'),
    );
    if (studentCount == 0) {
      await db.insert('student', {
        'child_name': '',
        'school': '',
        'class_name': '',
      });
    }

    final user = UserModel(
      id: userId,
      name: name.trim(),
      email: normalizedEmail,
    );
    await _saveSession(user);
    return {'success': true, 'user': user};
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final db = await _db;
    final normalizedEmail = email.toLowerCase().trim();

    final results = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [normalizedEmail, PasswordHasher.hash(password)],
    );

    if (results.isEmpty) {
      return {'success': false, 'messageKey': 'invalidCredentials'};
    }

    final user = UserModel.fromMap(results.first);
    await _saveSession(user);
    return {'success': true, 'user': user};
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userIdKey);
    await prefs.remove(_userNameKey);
    await prefs.remove(_userEmailKey);
    await prefs.setBool(_loggedInKey, false);
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_loggedInKey) ?? false;
  }

  Future<UserModel?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt(_userIdKey);
    if (id == null) return null;

    final db = await _db;
    final results = await db.query('users', where: 'id = ?', whereArgs: [id]);
    if (results.isEmpty) return null;
    return UserModel.fromMap(results.first);
  }

  Future<void> updateUserName(int userId, String name) async {
    final db = await _db;
    await db.update(
      'users',
      {'name': name.trim()},
      where: 'id = ?',
      whereArgs: [userId],
    );
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userNameKey, name.trim());
  }

  Future<void> _saveSession(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_userIdKey, user.id!);
    await prefs.setString(_userNameKey, user.name);
    await prefs.setString(_userEmailKey, user.email);
    await prefs.setBool(_loggedInKey, true);
  }
}
