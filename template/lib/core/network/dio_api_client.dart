import 'package:dio/dio.dart';
import 'package:getx_mvp_template/core/network/api_envelope.dart';
import 'package:getx_mvp_template/core/network/errors/app_error.dart';

/// Thin wrapper around Dio. Every method returns the unwrapped payload or
/// throws an [AppError].
class DioApiClient {
  DioApiClient(this._dio);

  final Dio _dio;

  static Dio createDio({
    required String baseUrl,
    List<Interceptor> interceptors = const [],
  }) {
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 60),
        contentType: Headers.jsonContentType,
        headers: {'Accept': 'application/json'},
      ),
    );
    dio.interceptors.addAll(interceptors);
    return dio;
  }

  Future<dynamic> get(String endpoint, {Map<String, dynamic>? queryParams}) {
    return _send(
      () => _dio.get<dynamic>(endpoint, queryParameters: queryParams),
    );
  }

  Future<dynamic> post(String endpoint, {Object? body}) {
    return _send(() => _dio.post<dynamic>(endpoint, data: body));
  }

  Future<dynamic> put(String endpoint, {Object? body}) {
    return _send(() => _dio.put<dynamic>(endpoint, data: body));
  }

  Future<dynamic> patch(String endpoint, {Object? body}) {
    return _send(() => _dio.patch<dynamic>(endpoint, data: body));
  }

  Future<dynamic> delete(String endpoint) {
    return _send(() => _dio.delete<dynamic>(endpoint));
  }

  Future<dynamic> _send(Future<Response<dynamic>> Function() request) async {
    try {
      final response = await request();
      return ApiEnvelope.unwrap(response.data);
    } catch (error) {
      throw AppError.from(error);
    }
  }
}
