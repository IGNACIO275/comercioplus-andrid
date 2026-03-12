import '../../domain/entities/dashboard_stats.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../datasources/dashboard_remote_data_source.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  final DashboardRemoteDataSource remoteDataSource;

  DashboardRepositoryImpl({required this.remoteDataSource});

  @override
  Future<DashboardStats> getDashboardStats() async {
    try {
      return await remoteDataSource.getDashboardStats();
    } catch (e) {
      // Re-lanzamos la excepción para que la capa de presentación (el provider)
      // pueda manejarla y mostrar un mensaje al usuario.
      rethrow;
    }
  }
}
