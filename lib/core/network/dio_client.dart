import 'package:dio/dio.dart';

import '../config/app_config.dart';
import 'api_interceptor.dart';

abstract final class DioClient {
  static Dio create() {
    final dio = Dio(
      BaseOptions(
        // Environment
        baseUrl: AppConfig.baseUrl,

        // Timeout
        connectTimeout: AppConfig.connectTimeout,
        receiveTimeout: AppConfig.receiveTimeout,
        sendTimeout: AppConfig.sendTimeout,

        // Headers
        headers: const {'Accept': 'application/json'},

        // Response
        responseType: ResponseType.json,
      ),
    );

    // Interceptors
    dio.interceptors.add(ApiInterceptor());

    return dio;
  }
}
