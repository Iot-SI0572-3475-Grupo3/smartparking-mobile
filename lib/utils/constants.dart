class AppConstants {
  // API Configuration
  static const String baseUrl = 'http://10.0.2.2:8080/api'; // Para emulador Android
  // static const String baseUrl = 'http://localhost:8080/api'; // Para iOS Simulator
  // static const String baseUrl = 'https://your-api.com/api'; // Para producción

  // Endpoints
  static const String loginEndpoint = '/auth/users/login';
  static const String registerEndpoint = '/auth/users/register/university-member';
  static const String recoverPasswordEndpoint = '/auth/users/recover-password';
  static const String resetPasswordEndpoint = '/auth/users/reset-password';

  // Storage Keys
  static const String tokenKey = 'auth_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userIdKey = 'user_id';
  static const String userEmailKey = 'user_email';

  // Validations
  static const String upcEmailDomain = '@upc.edu.pe';
  static const int passwordMinLength = 8;

  // UI Constants
  static const double borderRadius = 8.0;
  static const double paddingStandard = 16.0;
  static const double paddingLarge = 24.0;
}