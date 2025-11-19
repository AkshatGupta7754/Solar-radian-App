//lib/core/services/api_service.dart
import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';
import 'package:solar_radian/core/config/api_config.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  late Dio _dio;
  late CookieJar _cookieJar;
  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;

    // Configure Dio instance first
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Only setup cookie management for NON-web environments
    if (!kIsWeb) {
      try {
        final appDocDir = await getApplicationDocumentsDirectory();
        _cookieJar = PersistCookieJar(
          storage: FileStorage(appDocDir.path + "/.cookies/"),
        );

        // Add cookie manager interceptor ONLY for non-web
        _dio.interceptors.add(CookieManager(_cookieJar));
      } catch (e) {
        print('Failed to initialize cookie storage: $e');
        // Continue without cookie management
      }
    }

    // Add logging interceptor for debugging (works on both web and mobile)
    _dio.interceptors.add(
      LogInterceptor(
        request: true,
        requestHeader: true,
        requestBody: true,
        responseHeader: true,
        responseBody: true,
        error: true,
      ),
    );

    _isInitialized = true;
  }

  // GET request
  static Future<dynamic> get(
    String endpoint, {
    Map<String, String>? headers,
  }) async {
    final apiService = ApiService();
    await apiService.initialize();

    try {
      print('🌐 GET: $endpoint');
      final response = await apiService._dio.get(
        endpoint,
        options: Options(headers: headers),
      );
      print('✅ GET Success: $endpoint');
      return response.data;
    } on DioException catch (e) {
      print('❌ GET Error: ${e.message}');
      _handleDioError(e, 'GET');
      rethrow;
    }
  }

  // POST request
  static Future<dynamic> post(
    String endpoint,
    Map<String, dynamic> data, {
    Map<String, String>? headers,
  }) async {
    final apiService = ApiService();
    await apiService.initialize();

    try {
      print('🌐 POST: $endpoint');
      print('📦 Data: $data');

      final response = await apiService._dio.post(
        endpoint,
        data: data,
        options: Options(
          headers: headers,
          contentType: Headers.jsonContentType,
          responseType: ResponseType.json,
        ),
      );

      print('✅ POST Success: $endpoint');
      print('📦 Response: ${response.data}');
      return response.data;
    } on DioException catch (e) {
      print('❌ POST Error: ${e.message}');
      _handleDioError(e, 'POST');
      rethrow;
    }
  }

  // PUT request
  static Future<dynamic> put(
    String endpoint,
    Map<String, dynamic> data, {
    Map<String, String>? headers,
  }) async {
    final apiService = ApiService();
    await apiService.initialize();

    try {
      print('🌐 PUT: $endpoint');
      final response = await apiService._dio.put(
        endpoint,
        data: data,
        options: Options(headers: headers),
      );
      print('✅ PUT Success: $endpoint');
      return response.data;
    } on DioException catch (e) {
      print('❌ PUT Error: ${e.message}');
      _handleDioError(e, 'PUT');
      rethrow;
    }
  }

  // DELETE request
  static Future<void> delete(
    String endpoint, {
    Map<String, String>? headers,
  }) async {
    final apiService = ApiService();
    await apiService.initialize();

    try {
      print('🌐 DELETE: $endpoint');
      await apiService._dio.delete(
        endpoint,
        options: Options(headers: headers),
      );
      print('✅ DELETE Success: $endpoint');
    } on DioException catch (e) {
      print('❌ DELETE Error: ${e.message}');
      _handleDioError(e, 'DELETE');
      rethrow;
    }
  }

  // NEW: Multipart file upload with authentication
  static Future<dynamic> postMultipart(
    String endpoint,
    Map<String, dynamic> data,
    Uint8List fileBytes,
    String fileName, {
    required String token,
  }) async {
    final apiService = ApiService();
    await apiService.initialize();

    try {
      print('🌐 POST Multipart: $endpoint');

      final formData = FormData.fromMap({
        ...data,
        'photo': MultipartFile.fromBytes(fileBytes, filename: fileName),
      });

      final response = await apiService._dio.post(
        endpoint,
        data: formData,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
            // Content-Type will be set automatically by Dio for multipart
          },
        ),
      );

      print('✅ POST Multipart Success: $endpoint');
      return response.data;
    } on DioException catch (e) {
      print('❌ POST Multipart Error: ${e.message}');
      _handleDioError(e, 'POST Multipart');
      rethrow;
    }
  }

  static Future<dynamic> googleAuth(String accessToken, String idToken) async {
    final apiService = ApiService();
    await apiService.initialize();

    try {
      final response = await apiService._dio.post(
        '/auth/google/callback',
        data: {'access_token': accessToken, 'id_token': idToken},
      );
      return response.data;
    } on DioException catch (e) {
      print(
        'Google auth error: ${e.response?.statusCode} -> ${e.response?.data}',
      );
      rethrow;
    } catch (e) {
      print('Unexpected error: $e');
      rethrow;
    }
  }

  // Helper method to handle Dio errors
  static void _handleDioError(DioException e, String method) {
    print('🔍 Error Type: ${e.type}');
    print('🔍 Error Message: ${e.message}');
    print('🔍 Response Status: ${e.response?.statusCode}');
    print('🔍 Response Data: ${e.response?.data}');

    if (e.response?.statusCode == 403) {
      throw Exception(
        '🔐 Access Denied (403)\n\n'
        'You don\'t have permission to access this resource.',
      );
    } else if (e.type == DioExceptionType.connectionError) {
      throw Exception(
        '🌐 Network Connection Error\n\nCannot connect to the server.',
      );
    } else if (e.response != null) {
      throw Exception('🚨 Server Error (${e.response!.statusCode})');
    } else {
      throw Exception('❌ $method Request Failed: ${e.message}');
    }
  }
}
