import '../entities/dashboard_stats.dart';

abstract class DashboardRepository {
  /// Obtiene las estadísticas del panel para el comerciante.
  /// 
  /// Lanza una excepción si ocurre un error.
  Future<DashboardStats> getDashboardStats();
}
