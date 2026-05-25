// ============================================================
// FILE: lib/providers/auth_provider.dart
// ============================================================

import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _user;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _user != null;
  String? get errorMessage => _errorMessage;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final result = await ApiService.login(email: email, password: password);
      if (result['success'] == true) {
        final token = result['data']['token'] as String;
        ApiService.setToken(token);
        _user = UserModel.fromJson(result['data']['user']);
        _setLoading(false);
        return true;
      } else {
        _errorMessage = result['message'] ?? 'Đăng nhập thất bại';
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _errorMessage = 'Không thể kết nối server. Kiểm tra kết nối mạng.';
      _setLoading(false);
      return false;
    }
  }

  Future<bool> register(String name, String email, String password) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final result = await ApiService.register(
        name: name, email: email, password: password,
      );
      if (result['success'] == true) {
        final token = result['data']['token'] as String;
        ApiService.setToken(token);
        _user = UserModel.fromJson(result['data']['user']);
        _setLoading(false);
        return true;
      } else {
        _errorMessage = result['message'] ?? 'Đăng ký thất bại';
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _errorMessage = 'Không thể kết nối server. Kiểm tra kết nối mạng.';
      _setLoading(false);
      return false;
    }
  }

  void logout() {
    _user = null;
    ApiService.setToken(null);
    notifyListeners();
  }
}
