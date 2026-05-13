
import '../config/app_config.dart';
import '../models/user_model.dart';
import '../utils/token_storage.dart';
import 'api_service.dart';

class AuthService {
  final ApiService _api = ApiService();

  Future<Map<String, dynamic>> signUp({
    required String firstName,
    required String secondName,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    final response = await _api.post(
      AppConfig.signUp,
      data: {
        'firstName': firstName,
        'secondName': secondName,
        'email': email,
        'password': password,
        'confirmPassword': confirmPassword,
      },
    );
    return response.data;
  }

  Future<Map<String, dynamic>> verifyOtp({
    required String email,
    required String otp,
  }) async {
    final response = await _api.post(
      AppConfig.verifyOtp,
      data: {'email': email, 'otp': otp},
    );
    return response.data;
  }

  Future<Map<String, dynamic>> requestOtp(String email) async {
    final response = await _api.post(
      AppConfig.requestOtp,
      data: {'email': email},
    );
    return response.data;
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await _api.post(
      AppConfig.login,
      data: {'email': email, 'password': password},
    );

    final data = response.data;
    if (data['token'] != null) {
      await TokenStorage.saveToken(data['token']);
      final user = data['user'];
      await TokenStorage.saveUser(
        userId: user['id'] ?? '',
        firstName: user['firstName'] ?? '',
        secondName: user['secondName'] ?? '',
        email: user['email'] ?? '',
      );
    }
    return data;
  }

  Future<UserModel> getProfile() async {
    final response = await _api.get(AppConfig.profile);
    return UserModel.fromJson(response.data['user']);
  }

  Future<Map<String, dynamic>> updateProfile({
    String? firstName,
    String? secondName,
    String? email,
    String? password,
  }) async {
    final response = await _api.put(
      AppConfig.profile,
      data: {
        if (firstName != null) 'firstName': firstName,
        if (secondName != null) 'secondName': secondName,
        if (email != null) 'email': email,
        if (password != null) 'password': password,
      },
    );
    return response.data;
  }

  Future<void> logout() async {
    try {
      await _api.post(AppConfig.logout);
    } catch (_) {}
    await TokenStorage.clear();
  }

  Future<Map<String, dynamic>> requestPasswordReset(String email) async {
    final response = await _api.post(
      AppConfig.requestReset,
      data: {'email': email},
    );
    return response.data;
  }

  Future<Map<String, dynamic>> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    final response = await _api.post(
      '${AppConfig.resetPassword}/$token',
      data: {'newPassword': newPassword},
    );
    return response.data;
  }
}
