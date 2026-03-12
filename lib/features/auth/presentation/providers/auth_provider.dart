import 'package:flutter/material.dart';
import 'package:comercioplus/core/auth/token_storage.dart';
import 'package:comercioplus/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:comercioplus/features/auth/domain/entities/user.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRemoteDataSource _authDataSource = AuthRemoteDataSource();
  
  User? _user;
  String? _token;
  bool _isLoading = false;
  String? _error;
  bool _isInitialized = false;

  User? get user => _user;
  String? get token => _token;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _token != null && _user != null;
  // Getter que faltaba
  bool get isInitialized => _isInitialized;
  bool get isMerchant => _user?.role == 'comerciante' || _user?.role == 'merchant';

  // El constructor ahora está vacío para una inicialización segura.
  AuthProvider({required TokenStorage tokenStorage});

  // Método público para cargar los datos del usuario después de que la app se inicie.
  Future<void> initialize() async {
    // Evita la re-inicialización.
    if (_isInitialized) return;

    try {
      _token = await TokenStorage.getToken();
      final userData = await TokenStorage.getUser();
      
      if (_token != null && userData != null) {
        _user = User.fromJson(userData);
      }
    } catch (e) {
      debugPrint('Error al cargar el usuario guardado: $e');
    } finally {
      _isInitialized = true;
      // Notifica a los listeners de forma segura después de la inicialización.
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _authDataSource.login(email, password);
      
      debugPrint('📦 Respuesta completa login: $response');
      
      String? token;
      if (response['token'] != null) {
        token = response['token'];
      } else if (response['access_token'] != null) {
        token = response['access_token'];
      }
      
      if (token != null) {
        _token = token;
        await TokenStorage.saveToken(_token!);
      } else {
        throw Exception('No se recibió token de autenticación');
      }
      
      Map<String, dynamic>? userData;
      if (response['user'] != null) {
        userData = response['user'];
      } else {
        userData = response;
      }
      
      if (userData != null) {
        _user = User.fromJson(userData);
        await TokenStorage.saveUser(_user!.toJson());
      } else {
        throw Exception('No se recibieron datos del usuario');
      }
      
      _isLoading = false;
      notifyListeners();
      return true;
      
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _authDataSource.register(
        name: name,
        email: email,
        password: password,
        role: role,
      );
      
      debugPrint('📦 Respuesta completa registro: $response');
      
      String? token;
      if (response['token'] != null) {
        token = response['token'];
      } else if (response['access_token'] != null) {
        token = response['access_token'];
      }
      
      if (token != null) {
        _token = token;
        await TokenStorage.saveToken(_token!);
      } else {
        throw Exception('No se recibió token de autenticación');
      }
      
      Map<String, dynamic>? userData;
      if (response['user'] != null) {
        userData = response['user'];
      } else {
        userData = response;
      }
      
      if (userData != null) {
        _user = User.fromJson(userData);
        await TokenStorage.saveUser(_user!.toJson());
      } else {
        throw Exception('No se recibieron datos del usuario');
      }
      
      _isLoading = false;
      notifyListeners();
      return true;
      
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      if (_token != null) {
        await _authDataSource.logout(_token!);
      }
    } catch (e) {
      debugPrint('Error en logout: $e');
    } finally {
      _user = null;
      _token = null;
      await TokenStorage.clearAll();
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
