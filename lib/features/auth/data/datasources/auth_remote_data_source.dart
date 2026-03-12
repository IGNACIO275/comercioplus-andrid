import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:comercioplus/config/app_config.dart';
import 'package:comercioplus/core/api/api_client.dart';

class AuthRemoteDataSource {
  final ApiClient _apiClient = ApiClient();

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      debugPrint('🔵 Intentando login con: $email');
      debugPrint('📤 URL: ${AppConfig.apiBaseUrl}/login');
      
      final response = await _apiClient.post(
        '/login',
        data: {
          'email': email,
          'password': password,
          'device_name': 'mobile_app', // FIX: Added device_name for Sanctum
        },
      );
      
      debugPrint('🟢 Respuesta login: $response');
      return response;
      
    } on DioException catch (e) {
      debugPrint('🔴 Error Dio login: ${e.message}');
      debugPrint('🔴 Código: ${e.response?.statusCode}');
      debugPrint('🔴 Data: ${e.response?.data}');
      
      if (e.response != null) {
        throw Exception(_handleError(e.response!.data));
      } else {
        throw Exception('Error de conexión: ${e.message}');
      }
    } catch (e) {
      debugPrint('🔴 Error inesperado login: $e');
      throw Exception('Error inesperado: $e');
    }
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    try {
      debugPrint('🔵 Intentando registro con: $email');
      debugPrint('📤 URL: ${AppConfig.apiBaseUrl}/register');
      debugPrint('📦 Datos: name=$name, email=$email, role=$role');
      
      final response = await _apiClient.post(
        '/register',
        data: {
          'name': name,
          'email': email,
          'password': password,
          'password_confirmation': password,
          'role': role,
        },
      );
      
      debugPrint('🟢 Respuesta registro: $response');
      return response;
      
    } on DioException catch (e) {
      debugPrint('🔴 Error Dio registro: ${e.message}');
      debugPrint('🔴 Código: ${e.response?.statusCode}');
      debugPrint('🔴 Data: ${e.response?.data}');
      
      if (e.response != null) {
        throw Exception(_handleError(e.response!.data));
      } else {
        throw Exception('Error de conexión: ${e.message}');
      }
    } catch (e) {
      debugPrint('🔴 Error inesperado registro: $e');
      throw Exception('Error inesperado: $e');
    }
  }

  Future<void> logout(String token) async {
    try {
      await _apiClient.post(
        '/logout',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );
    } catch (e) {
      // Ignorar error en logout
    }
  }

  String _handleError(Map<String, dynamic> errorData) {
    if (errorData.containsKey('message')) {
      return errorData['message'];
    } else if (errorData.containsKey('error')) {
      return errorData['error'];
    } else if (errorData.containsKey('errors')) {
      final errors = errorData['errors'];
      if (errors is Map) {
        final firstError = errors.values.first;
        if (firstError is List && firstError.isNotEmpty) {
          return firstError.first;
        }
      }
      return 'Error de validación';
    } else {
      return 'Error en la autenticación';
    }
  }
}
