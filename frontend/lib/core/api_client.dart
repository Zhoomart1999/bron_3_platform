import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Global API client with automatic JWT injection.
/// Usage: ApiClient.instance.get('/path')
/// Or via the static dio: ApiClient.dio.get('/path')
class ApiClient {
  ApiClient._();
  static final ApiClient instance = ApiClient._();

  late final Dio _dio;
  bool _initialized = false;

  /// The underlying Dio instance (for AuthProvider and advanced usage)
  static Dio get dio => instance._dio;

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    _dio = Dio(BaseOptions(
      baseUrl: const String.fromEnvironment('API_URL', defaultValue: 'http://localhost:3000'),
      connectTimeout: const Duration(seconds: 12),
      receiveTimeout: const Duration(seconds: 12),
      headers: {'Content-Type': 'application/json'},
    ));

    // Auto-inject JWT token on every request
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString('auth_token');
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
    ));
  }

  // ── HTTP instance methods ─────────────────────────────────────────────────
  Future<Response<dynamic>> get(String path, {Map<String, dynamic>? queryParameters}) =>
      _dio.get(path, queryParameters: queryParameters);

  Future<Response<dynamic>> post(String path, {dynamic data}) =>
      _dio.post(path, data: data);

  Future<Response<dynamic>> patch(String path, {dynamic data}) =>
      _dio.patch(path, data: data);

  Future<Response<dynamic>> delete(String path) => _dio.delete(path);

  /// Helper to upload a file (Multipart Form Data)
  Future<String?> uploadFile(String filePath) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(filePath),
      });
      final response = await _dio.post('/upload', data: formData);
      if (response.statusCode == 201 && response.data['success'] == 1) {
        // Return full url
        return '${_dio.options.baseUrl}${response.data['file']['url']}';
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // ── Token / role / business helpers ──────────────────────────────────────
  static Future<void> setToken(String token) async {
    await (await SharedPreferences.getInstance()).setString('auth_token', token);
  }

  static Future<String?> getToken() async =>
      (await SharedPreferences.getInstance()).getString('auth_token');

  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('auth_role');
    await prefs.remove('business_id');
  }

  static Future<bool> isLoggedIn() async {
    final tok = await getToken();
    return tok != null && tok.isNotEmpty;
  }

  static Future<void> setBusinessId(String id) async =>
      (await SharedPreferences.getInstance()).setString('business_id', id);

  static Future<String?> getBusinessId() async =>
      (await SharedPreferences.getInstance()).getString('business_id');

  static Future<void> setRole(String role) async =>
      (await SharedPreferences.getInstance()).setString('auth_role', role);

  static Future<String?> getRole() async =>
      (await SharedPreferences.getInstance()).getString('auth_role');
}
