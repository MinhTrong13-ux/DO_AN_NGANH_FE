// Đường dẫn: lib/features/auth/providers/auth_provider.dart
import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();

  bool _isLoading = false;
  String _errorMessage = '';

  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  Future<bool> login(String phone, String password) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners(); // Báo cho giao diện cập nhật UI thành trạng thái Loading

    try {
      final success = await _authService.login(phone, password);
      _isLoading = false;
      notifyListeners();
      return success;
    } catch (e) {
      _isLoading = false;
      // Cắt bỏ chữ 'Exception: ' dư thừa khi in lỗi
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }
}