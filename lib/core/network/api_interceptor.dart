import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class ApiInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Add custom request headers or authentication here.

    if (kDebugMode) {
      debugPrint('[API] REQUEST ${options.method}');
    }

    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    if (kDebugMode) {
      debugPrint(
        '[API] RESPONSE ${response.statusCode} '
        '${response.requestOptions.method}',
      );
    }

    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode && err.type != DioExceptionType.cancel) {
      debugPrint(
        '[API] ERROR ${err.response?.statusCode ?? '-'} '
        '${err.requestOptions.method} '
        '${err.type.name}',
      );
    }

    handler.next(err);
  }
}
