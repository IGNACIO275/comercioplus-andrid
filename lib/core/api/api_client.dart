import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:comercioplus/config/app_config.dart';
import 'package:comercioplus/core/auth/token_storage.dart';
import 'package:comercioplus/core/utils/logger.dart';

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  late final Dio _dio;

  factory ApiClient() => _instance;

  ApiClient._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.apiBaseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    _dio.interceptors.add(AuthInterceptor());
    _dio.interceptors.add(LoggingInterceptor());
    _dio.interceptors.add(RetryInterceptor(_dio));
  }

  Dio get dio => _dio;

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dio.get(
        path,
        queryParameters: queryParameters,
        options: options,
      );
      return response.data;
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<dynamic> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dio.post(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
      return response.data;
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<dynamic> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dio.put(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
      return response.data;
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<dynamic> delete(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dio.delete(
        path,
        queryParameters: queryParameters,
        options: options,
      );
      return response.data;
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  void _handleError(dynamic error) {
    // El LoggingInterceptor ya se encarga de esto
  }
}

// --- AUTH INTERCEPTOR ---
class AuthInterceptor extends Interceptor {
  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await TokenStorage.getToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      await TokenStorage.clearAll();
      Logger.warning('Token inválido o expirado. Almacenamiento limpiado.');
    }
    handler.next(err);
  }
}

// --- LOGGING INTERCEPTOR (Corregido) ---
class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (kDebugMode) {
      Logger.info('↗️ REQUEST: ${options.method} ${options.uri}');
      if (options.data != null) {
        Logger.debug('   Payload: ${options.data}');
      }
    }
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      // ¡CORREGIDO! Usamos Logger.info en lugar del inexistente Logger.success
      Logger.info('↘️ RESPONSE: ${response.statusCode} ${response.requestOptions.uri}');
      if (kDebugMode && response.data != null) {
          Logger.debug('   Data: ${response.data}');
      }
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      Logger.error('‼️ ERROR: ${err.response?.statusCode} ${err.requestOptions.uri}');
      if (err.response != null) {
        Logger.error('   Data: ${err.response?.data}');
      }
    }
    handler.next(err);
  }
}

// --- RETRY INTERCEPTOR ---
class RetryInterceptor extends Interceptor {
  final Dio dio;
  int _retryCount = 0;
  static const _maxRetry = 3;

  RetryInterceptor(this.dio);

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    if (_shouldRetry(err) && _retryCount < _maxRetry) {
      _retryCount++;
      Logger.warning('Reintentando... ($_retryCount/$_maxRetry)');
      await Future.delayed(Duration(seconds: 1 * _retryCount));
      try {
        final response = await dio.fetch(err.requestOptions);
        _retryCount = 0;
        return handler.resolve(response);
      } catch (e) {
        return handler.next(err);
      }
    }
    _retryCount = 0;
    handler.next(err);
  }

  bool _shouldRetry(DioException err) {
    return err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.unknown ||
        (err.response?.statusCode ?? 0) >= 500;
  }
}
