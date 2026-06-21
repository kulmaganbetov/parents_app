import 'package:flutter/foundation.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _repository = AuthRepository();

  UserModel? _user;
  bool _loading = false;
  String? _errorKey;

  UserModel? get user => _user;
  bool get loading => _loading;
  String? get errorKey => _errorKey;

  Future<void> init() async {
    _user = await _repository.getCurrentUser();
    notifyListeners();
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _loading = true;
    _errorKey = null;
    notifyListeners();

    final result = await _repository.register(
      name: name,
      email: email,
      password: password,
    );

    _loading = false;
    if (result['success'] == true) {
      _user = result['user'] as UserModel;
      _errorKey = null;
      notifyListeners();
      return true;
    }

    _errorKey = result['messageKey'] as String?;
    notifyListeners();
    return false;
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _loading = true;
    _errorKey = null;
    notifyListeners();

    final result = await _repository.login(
      email: email,
      password: password,
    );

    _loading = false;
    if (result['success'] == true) {
      _user = result['user'] as UserModel;
      _errorKey = null;
      notifyListeners();
      return true;
    }

    _errorKey = result['messageKey'] as String?;
    notifyListeners();
    return false;
  }

  Future<void> logout() async {
    await _repository.logout();
    _user = null;
    notifyListeners();
  }

  Future<bool> isLoggedIn() => _repository.isLoggedIn();

  Future<void> updateName(String name) async {
    if (_user?.id == null) return;
    await _repository.updateUserName(_user!.id!, name);
    _user = _user!.copyWith(name: name);
    notifyListeners();
  }
}
