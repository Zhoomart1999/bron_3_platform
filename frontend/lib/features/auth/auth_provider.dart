import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';

class AuthProvider extends ChangeNotifier {
  final Dio _dio;
  String? _token;
  bool _isAuthenticated = false;

  AuthProvider(this._dio) {
    _loadToken();
  }

  bool get isAuthenticated => _isAuthenticated;
  String? get token => _token;

  Future<void> _loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
    
    if (_token != null) {
      _isAuthenticated = true;
      _dio.options.headers['Authorization'] = 'Bearer $_token';
      // Optionally, verify token validity with backend here
    }
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    try {
      final response = await _dio.post('/auth/login', data: {
        'email': email,
        'password': password,
      });

      if (response.statusCode == 200 || response.statusCode == 201) {
        _token = response.data['access_token'];
        if (_token != null) {
            _isAuthenticated = true;
            _dio.options.headers['Authorization'] = 'Bearer $_token';
            
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString('auth_token', _token!);
            notifyListeners();
            return true;
        }
      }
      return false;
    } catch (e) {
      print('Login Error: $e');
      return false;
    }
  }

  String? _lastError;
  String? get lastError => _lastError;

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required bool isBusiness,
  }) async {
    _lastError = null;
    try {
      final response = await _dio.post('/auth/signup', data: {
        'name': name,
        'email': email,
        'password': password,
        'role': isBusiness ? 'BUSINESS' : 'USER',
      });

      if (response.statusCode == 200 || response.statusCode == 201) {
         // Backend already returns access_token from register
         final token = response.data['access_token'];
         if (token != null) {
           _token = token;
           _isAuthenticated = true;
           _dio.options.headers['Authorization'] = 'Bearer $_token';
           final prefs = await SharedPreferences.getInstance();
           await prefs.setString('auth_token', _token!);
           notifyListeners();
           return true;
         }
         return false;
      }
      _lastError = 'Ошибка сервера: ${response.statusCode}';
      return false;
    } catch (e) {
      if (e is DioException && e.response != null) {
        final msg = e.response?.data?['message'];
        if (msg != null && msg.toString().contains('already exists')) {
          _lastError = 'Пользователь с таким email уже существует';
        } else {
          _lastError = msg?.toString() ?? 'Ошибка сервера';
        }
      } else {
        _lastError = 'Нет соединения с сервером';
      }
      print('Registration Error: $e');
      return false;
    }
  }

  Future<void> logout() async {
    _token = null;
    _isAuthenticated = false;
    _dio.options.headers.remove('Authorization');
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    notifyListeners();
  }
}
