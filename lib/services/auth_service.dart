import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/auth_response_model.dart';
import '../models/user_model.dart';
import '../utils/constants.dart';
import 'api_service.dart';

class AuthService {
  static final _storage = FlutterSecureStorage();

  // Login
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await ApiService.post(
      endpoint: AppConstants.loginEndpoint,
      body: {
        'email': email,
        'password': password,
      },
    );

    if (response['success']) {
      final authResponse = AuthResponseModel.fromJson(response['data']);

      // Guardar tokens de forma segura
      await _storage.write(key: AppConstants.tokenKey, value: authResponse.accessToken);
      await _storage.write(key: AppConstants.refreshTokenKey, value: authResponse.refreshToken);
      await _storage.write(key: AppConstants.userIdKey, value: authResponse.user.userId);
      await _storage.write(key: AppConstants.userEmailKey, value: authResponse.user.email);

      return {
        'success': true,
        'user': authResponse.user,
        'message': 'Inicio de sesión exitoso',
      };
    }

    return response;
  }

  // Register
  static Future<Map<String, dynamic>> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    final response = await ApiService.post(
      endpoint: AppConstants.registerEndpoint,
      body: {
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'password': password,
      },
    );

    return response;
  }

  // Recover Password (Step 1)
  static Future<Map<String, dynamic>> recoverPassword({
    required String email,
  }) async {
    final response = await ApiService.post(
      endpoint: AppConstants.recoverPasswordEndpoint,
      body: {
        'email': email,
      },
    );

    return response;
  }

  // Reset Password (Step 2)
  static Future<Map<String, dynamic>> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    final response = await ApiService.post(
      endpoint: AppConstants.resetPasswordEndpoint,
      body: {
        'token': token,
        'newPassword': newPassword,
      },
    );

    return response;
  }

  // Logout
  static Future<void> logout() async {
    await _storage.delete(key: AppConstants.tokenKey);
    await _storage.delete(key: AppConstants.refreshTokenKey);
    await _storage.delete(key: AppConstants.userIdKey);
    await _storage.delete(key: AppConstants.userEmailKey);
  }

  // Get saved token
  static Future<String?> getToken() async {
    return await _storage.read(key: AppConstants.tokenKey);
  }

  // Check if user is logged in
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }
}