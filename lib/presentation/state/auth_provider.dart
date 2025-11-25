import 'package:flutter/material.dart';
import '../../data/services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();

  bool _isLoading = false;
  String? _errorMessage;

  // Dışarıdan okunabilir değişkenler
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<bool> login(String username, String password) async {
    // 1. İşlem başladı, UI'ya haber ver (loading dönsün)
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    // 2. Servisi çağır
    final success = await _authService.login(username, password);

    // 3. İşlem bitti
    _isLoading = false;
    
    if (!success) {
      _errorMessage = "Giriş başarısız. Bilgileri kontrol edin.";
    }

    notifyListeners(); // UI güncellensin
    return success;
  }
}