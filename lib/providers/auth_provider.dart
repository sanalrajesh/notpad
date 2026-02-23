import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider with ChangeNotifier {
  bool _isLoggedIn = false;
  String? _userEmail;
  bool _isInitialized = false;

  bool get isLoggedIn => _isLoggedIn;
  String? get userEmail => _userEmail;
  bool get isInitialized => _isInitialized;

  AuthProvider() {
    _loadAuthState();
  }

  Future<void> _loadAuthState() async {
    final prefs = await SharedPreferences.getInstance();
    _isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    // Always normalize loaded email
    _userEmail = prefs.getString('userEmail')?.toLowerCase().trim();
    _isInitialized = true;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    // Normalize input
    final normalizedEmail = email.toLowerCase().trim();
    
    // Dummy authentication logic
    if (normalizedEmail.isNotEmpty && password.length >= 6) {
      _isLoggedIn = true;
      _userEmail = normalizedEmail;
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', true);
      await prefs.setString('userEmail', normalizedEmail);
      
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<void> logout() async {
    _isLoggedIn = false;
    _userEmail = null;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('isLoggedIn');
    await prefs.remove('userEmail');
    
    notifyListeners();
  }
}
