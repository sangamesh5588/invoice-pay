import 'package:flutter/foundation.dart';
class AuthProvider extends ChangeNotifier {
  bool _isLoggedIn = false;
  bool _isLoading = false;
  String? _userEmail;
  String? _userName;
  bool get isLoggedIn => _isLoggedIn;
  bool get isLoading => _isLoading;
  String? get userEmail => _userEmail;
  String? get userName => _userName;
  // Add missing property
  bool get isGstVerified => false;
  Future<void> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      // TODO: Implement login logic
      _isLoggedIn = true;
      _userEmail = email;
      notifyListeners();
    } catch (e) {
      print('Login error: ');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  Future<void> logout() async {
    _isLoggedIn = false;
    _userEmail = null;
    _userName = null;
    notifyListeners();
  }
  Future<void> signup(String email, String password, String name) async {
    _isLoading = true;
    notifyListeners();
    try {
      // TODO: Implement signup logic
      _isLoggedIn = true;
      _userEmail = email;
      _userName = name;
      notifyListeners();
    } catch (e) {
      print('Signup error: ');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
