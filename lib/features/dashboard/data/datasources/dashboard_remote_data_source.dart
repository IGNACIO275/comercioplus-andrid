import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import '../../../../core/api/api_client.dart';
import '../../domain/entities/dashboard_stats.dart';

class DashboardRemoteDataSource {
  final ApiClient _apiClient = ApiClient();

  Future<DashboardStats> getDashboardStats() async {
    try {
      debugPrint('🔵 Obteniendo estadísticas del dashboard...');
      
      // ¡CORREGIDO DE NUEVO! Quitamos el /api duplicado.
      // El ApiClient ya se encarga de añadir el prefijo /api.
      final response = await _apiClient.get('/merchant/dashboard');
      
      debugPrint('🟢 Respuesta del dashboard: $response');
      
      // Usamos el factory `fromJson` que modificamos para que entienda la respuesta de la API
      return DashboardStats.fromJson(response);
      
    } on DioException catch (e) {
      debugPrint('🔴 Error Dio al obtener stats: ${e.message}');
      debugPrint('🔴 Código: ${e.response?.statusCode}');
      debugPrint('🔴 Data: ${e.response?.data}');
      throw Exception('No se pudieron cargar los datos del panel. Inténtalo de nuevo.');
    } catch (e) {
      debugPrint('🔴 Error inesperado al obtener stats: $e');
      throw Exception('Ocurrió un error inesperado.');
    }
  }
}
