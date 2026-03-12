import 'package:dio/dio.dart';
import 'package:comercioplus/core/api/api_client.dart';
import '../../domain/entities/store_settings.dart';

abstract class IStoreSettingsRemoteDataSource {
  Future<StoreSettings> fetchStoreSettings();
  Future<void> saveStoreSettings(StoreSettings settings);
}

class StoreSettingsRemoteDataSource implements IStoreSettingsRemoteDataSource {
  final ApiClient _apiClient;

  StoreSettingsRemoteDataSource({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  @override
  Future<StoreSettings> fetchStoreSettings() async {
    try {
      final response = await _apiClient.get('/merchant/store');
      if (response != null && response['data'] != null) {
        return StoreSettings.fromJson(response['data']);
      } else {
        throw DioException(requestOptions: RequestOptions(path: '/merchant/store'), message: 'Respuesta inesperada del servidor');
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        // CORRECCIÓN: Llamar al constructor con valores por defecto en lugar del método inexistente `defaults()`.
        return StoreSettings(name: '', isPublic: false);
      }
      rethrow;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> saveStoreSettings(StoreSettings settings) async {
    try {
      final data = settings.toJson();
      await _apiClient.put('/merchant/store', data: data);
    } catch (e) {
      rethrow;
    }
  }
}
