import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/auth_service.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthService _authService = AuthService();

  User? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Login action
  Future<bool> login(String nomorInduk, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _authService.login(nomorInduk, password);

    _isLoading = false;
    if (result['success'] == true) {
      _currentUser = result['user'] as User;
      notifyListeners();
      return true;
    } else {
      _errorMessage = result['message'] as String;
      notifyListeners();
      return false;
    }
  }

  // Check current session on app startup
  Future<bool> checkAuthStatus() async {
    _isLoading = true;
    notifyListeners();

    final hasToken = await _authService.hasToken();
    final role = await _authService.getRole();

    _isLoading = false;
    if (hasToken && role != null) {
      // Mock loading current user profile details
      // In production, we'd fetch this from a profile endpoint like /api/siswa/profil or /api/guru/profil
      _currentUser = User(
        id: 0, 
        nama: 'User Session', 
        nomorInduk: '', 
        role: role,
      );
      notifyListeners();
      return true;
    }
    
    _currentUser = null;
    notifyListeners();
    return false;
  }

  // Logout action
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    await _authService.logout();
    _currentUser = null;
    _isLoading = false;
    
    notifyListeners();
  }
}
