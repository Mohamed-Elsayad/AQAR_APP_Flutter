import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../utils/token_storage.dart';
import '../services/socket_service.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final SocketService _socketService = SocketService();

  AuthStatus _status = AuthStatus.unknown;
  UserModel? _user;
  String? _error;
  bool _loading = false;

  AuthStatus get status => _status;
  UserModel? get user => _user;
  String? get error => _error;
  bool get loading => _loading;
  bool get isLoggedIn => _status == AuthStatus.authenticated;

  Future<void> checkAuthStatus() async {
    final loggedIn = await TokenStorage.isLoggedIn();
    if (loggedIn) {
      try {
        _user = await _authService.getProfile();
        _status = AuthStatus.authenticated;
        _socketService.connect(); // Connect socket on app start if logged in
      } catch (_) {
        _status = AuthStatus.unauthenticated;
      }
    } else {
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await _authService.login(email: email, password: password);
      _user = UserModel.fromJson(data['user']);
      _status = AuthStatus.authenticated;
      _socketService.connect(); // Connect socket on login
      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = _extractError(e);
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> signUp({
    required String firstName,
    required String secondName,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await _authService.signUp(
        firstName: firstName,
        secondName: secondName,
        email: email,
        password: password,
        confirmPassword: confirmPassword,
      );
      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = _extractError(e);
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> verifyOtp(String email, String otp) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await _authService.verifyOtp(email: email, otp: otp);
      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = _extractError(e);
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> requestOtp(String email) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await _authService.requestOtp(email);
      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = _extractError(e);
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    _socketService.disconnect(); // Disconnect socket on logout
    _user = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  Future<void> loadProfile() async {
    try {
      _user = await _authService.getProfile();
      notifyListeners();
    } catch (_) {}
  }

  String _extractError(dynamic e) {
    try {
      final data = (e as dynamic).response?.data;
      if (data is Map) return data['msg'] ?? 'An error occurred';
    } catch (_) {}
    return e.toString();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
