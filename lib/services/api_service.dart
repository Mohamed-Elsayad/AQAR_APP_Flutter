import 'package:dio/dio.dart';
import '../config/app_config.dart';
import '../utils/token_storage.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  late final Dio _dio;

  void init() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Content-Type': 'application/json',
          // Required for ngrok to avoid browser warning page
          'ngrok-skip-browser-warning': 'true',
        },
      ),
    );

    // Interceptor: attach token to every request
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await TokenStorage.getToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (DioException e, handler) {
          return handler.next(e);
        },
      ),
    );
  }

  // ─── GET ──────────────────────────────────────────────
  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParams,
  }) async {
    return await _dio.get(path, queryParameters: queryParams);
  }

  // ─── POST ─────────────────────────────────────────────
  Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParams,
  }) async {
    return await _dio.post(path, data: data, queryParameters: queryParams);
  }

  // ─── POST multipart ───────────────────────────────────
  Future<Response> postForm(
    String path, {
    required FormData formData,
  }) async {
    return await _dio.post(
      path,
      data: formData,
      options: Options(contentType: 'multipart/form-data'),
    );
  }

  // ─── PUT ──────────────────────────────────────────────
  Future<Response> put(
    String path, {
    dynamic data,
  }) async {
    return await _dio.put(path, data: data);
  }

  // ─── PUT multipart ────────────────────────────────────
  Future<Response> putForm(
    String path, {
    required FormData formData,
  }) async {
    return await _dio.put(
      path,
      data: formData,
      options: Options(contentType: 'multipart/form-data'),
    );
  }

  // ─── PATCH ────────────────────────────────────────────
  Future<Response> patch(String path, {dynamic data}) async {
    return await _dio.patch(path, data: data);
  }

  // ─── DELETE ───────────────────────────────────────────
  Future<Response> delete(String path) async {
    return await _dio.delete(path);
  }
}
