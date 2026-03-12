import 'package:flutter/foundation.dart';
import '../../domain/entities/dashboard_stats.dart';
import '../../domain/repositories/dashboard_repository.dart';

enum DashboardState { initial, loading, loaded, error }

class DashboardProvider extends ChangeNotifier {
  final DashboardRepository _repository;

  DashboardProvider(this._repository);

  // Estado de la carga
  DashboardState _state = DashboardState.initial;
  DashboardState get state => _state;

  // Datos del dashboard
  late DashboardStats _stats;
  DashboardStats get stats => _stats;

  // Mensaje de error
  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  // Método principal para obtener los datos
  Future<void> fetchDashboardData() async {
    try {
      _state = DashboardState.loading;
      notifyListeners(); // Notifica a la UI que estamos cargando
      
      _stats = await _repository.getDashboardStats();
      
      _state = DashboardState.loaded;
      notifyListeners(); // Notifica a la UI que los datos están listos

    } catch (e) {
      _errorMessage = e.toString();
      _state = DashboardState.error;
      notifyListeners(); // Notifica a la UI que hubo un error
    }
  }
}
