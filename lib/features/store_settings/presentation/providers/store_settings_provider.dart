import 'package:flutter/material.dart';

import '../../data/datasources/store_settings_remote_data_source.dart';
import '../../domain/entities/store_settings.dart';

/// Enum para representar los diferentes estados de la pantalla de configuración de la tienda.
enum StoreSettingsState {
  initial,  // Estado inicial, antes de cualquier carga.
  loading,  // Cargando los datos iniciales.
  loaded,   // Datos cargados exitosamente.
  saving,   // Guardando los cambios.
  error,    // Ocurrió un error.
}

class StoreSettingsProvider extends ChangeNotifier {
  final StoreSettingsRemoteDataSource _dataSource = StoreSettingsRemoteDataSource();

  StoreSettingsState _state = StoreSettingsState.initial;
  StoreSettingsState get state => _state;

  StoreSettings? _settings;
  StoreSettings? get settings => _settings;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  /// Carga la configuración de la tienda desde la API.
  Future<void> fetchStoreSettings() async {
    if (_state == StoreSettingsState.loading) return;

    _state = StoreSettingsState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      // CORRECCIÓN: El método se llama fetchStoreSettings, no getStoreSettings.
      _settings = await _dataSource.fetchStoreSettings(); 
      _state = StoreSettingsState.loaded;
    } catch (e) {
      _errorMessage = 'Error al cargar la tienda: ${e.toString().replaceAll('Exception: ', '')}';
      _state = StoreSettingsState.error;
    } finally {
      notifyListeners();
    }
  }

  /// Guarda los cambios en la configuración de la tienda.
  /// 
  /// [updatedSettings]: El objeto con la nueva información de la tienda.
  Future<bool> saveStoreSettings(StoreSettings updatedSettings) async {
    _state = StoreSettingsState.saving;
    _errorMessage = null;
    notifyListeners();

    try {
      // CORRECIÓN: El método se llama saveStoreSettings y no devuelve nada.
      await _dataSource.saveStoreSettings(updatedSettings);
      
      // Actualizamos el estado local para reflejar los cambios en la UI inmediatamente.
      _settings = updatedSettings;
      
      _state = StoreSettingsState.loaded; // Vuelve al estado cargado.
      return true; // Indica éxito.
    } catch (e) {
      _errorMessage = 'Error al guardar los cambios: ${e.toString().replaceAll('Exception: ', '')}';
      _state = StoreSettingsState.error;
      return false; // Indica fallo.
    } finally {
      notifyListeners();
    }
  }
}
