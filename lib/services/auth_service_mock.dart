import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/auth_response_model.dart';
import '../models/user_model.dart';
import '../utils/constants.dart';

class AuthServiceMock {
  static final _storage = FlutterSecureStorage();

  // Usuarios de prueba simulados
  static final List<Map<String, dynamic>> _mockUsers = [
    {
      'email': 'test@upc.edu.pe',
      'password': '12345678',
      'firstName': 'Juan',
      'lastName': 'Pérez',
      'userId': 'user-001',
    },
    {
      'email': 'maria@upc.edu.pe',
      'password': 'password123',
      'firstName': 'María',
      'lastName': 'García',
      'userId': 'user-002',
    },
  ];

  // Login simulado
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    // Simular delay de red
    await Future.delayed(Duration(seconds: 1));

    // Buscar usuario en la lista mock
    final user = _mockUsers.firstWhere(
          (u) => u['email'] == email && u['password'] == password,
      orElse: () => {},
    );

    if (user.isEmpty) {
      return {
        'success': false,
        'error': 'Credenciales incorrectas',
      };
    }

    // Crear token falso
    final fakeToken = 'mock-token-${DateTime.now().millisecondsSinceEpoch}';

    // Guardar tokens
    await _storage.write(key: AppConstants.tokenKey, value: fakeToken);
    await _storage.write(key: AppConstants.refreshTokenKey, value: 'mock-refresh-token');
    await _storage.write(key: AppConstants.userIdKey, value: user['userId']);
    await _storage.write(key: AppConstants.userEmailKey, value: user['email']);

    final userModel = UserModel(
      userId: user['userId'],
      email: user['email'],
      firstName: user['firstName'],
      lastName: user['lastName'],
      role: 'UNIVERSITY_MEMBER',
      status: 'ACTIVE',
    );

    return {
      'success': true,
      'user': userModel,
      'message': 'Inicio de sesión exitoso',
    };
  }

  // Register simulado
  static Future<Map<String, dynamic>> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    // Simular delay de red
    await Future.delayed(Duration(seconds: 1));

    // Verificar si el email ya existe
    final exists = _mockUsers.any((u) => u['email'] == email);

    if (exists) {
      return {
        'success': false,
        'error': 'El correo ya está registrado',
      };
    }

    // Agregar nuevo usuario a la lista mock
    _mockUsers.add({
      'email': email,
      'password': password,
      'firstName': firstName,
      'lastName': lastName,
      'userId': 'user-${_mockUsers.length + 1}',
    });

    return {
      'success': true,
      'message': 'Usuario registrado exitosamente',
    };
  }

  // Recover Password simulado
  static Future<Map<String, dynamic>> recoverPassword({
    required String email,
  }) async {
    await Future.delayed(Duration(seconds: 1));

    final exists = _mockUsers.any((u) => u['email'] == email);

    if (!exists) {
      return {
        'success': false,
        'error': 'El correo no está registrado',
      };
    }

    return {
      'success': true,
      'message': 'Código de recuperación enviado',
    };
  }

  // Reset Password simulado
  static Future<Map<String, dynamic>> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    await Future.delayed(Duration(seconds: 1));

    return {
      'success': true,
      'message': 'Contraseña actualizada exitosamente',
    };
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