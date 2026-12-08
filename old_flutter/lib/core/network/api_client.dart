import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ApiClient {
  ApiClient._();

  static final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 0,
      printEmojis: true,
    ),
  );

  static final Dio _dio =
      Dio(
          BaseOptions(
            baseUrl: AppConstants.baseUrl,
            connectTimeout: const Duration(seconds: 30),
            receiveTimeout: const Duration(seconds: 30),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          ),
        )
        ..interceptors.addAll([
          _AuthInterceptor(),
          if (kDebugMode) _LoggerInterceptor(_logger),
        ]);

  static Dio get instance => _dio;
}

class _LoggerInterceptor extends Interceptor {
  final Logger logger;

  _LoggerInterceptor(this.logger);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    logger.i('''
URL --> ${options.uri}
METHOD --> ${options.method}
HEADERS --> ${_maskedHeaders(options.headers)}
QUERY PARAMETERS --> ${options.queryParameters}
BODY --> ${options.data}
''');
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    logger.i('''
URL --> ${response.realUri}
STATUS CODE --> ${response.statusCode}
HEADERS --> ${_maskedHeaders(response.requestOptions.headers)}
BODY --> ${_formatBody(response.data)}
''');
    handler.next(response);
  }

  @override
  void onError(DioException error, ErrorInterceptorHandler handler) {
    logger.e('''
URL --> ${error.requestOptions.uri}
STATUS CODE --> ${error.response?.statusCode}
HEADERS --> ${_maskedHeaders(error.requestOptions.headers)}
ERROR TYPE --> ${error.type}
ERROR MESSAGE --> ${error.message}
BODY --> ${error.response?.data}
''');
    handler.next(error);
  }

  String _formatBody(dynamic body) {
    if (body == null) return 'null';

    try {
      return const JsonEncoder.withIndent('  ').convert(body);
    } catch (_) {
      return body.toString();
    }
  }

  Map<String, dynamic> _maskedHeaders(Map<String, dynamic> headers) {
    final safeHeaders = Map<String, dynamic>.from(headers);

    for (final key in safeHeaders.keys.toList()) {
      if (key.toLowerCase() == 'authorization') {
        safeHeaders[key] = 'Bearer ***';
      }
    }

    return safeHeaders;
  }
}

class _AuthInterceptor extends Interceptor {
  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final session = Supabase.instance.client.auth.currentSession;
    final token = session?.accessToken;

    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      debugPrint('═══ 401 UNAUTHORIZED DETECTED ═══');
      debugPrint('Attempting to refresh token...');
      try {
        final authResponse = await Supabase.instance.client.auth
            .refreshSession();
        final newToken = authResponse.session?.accessToken;

        if (newToken != null) {
          debugPrint('Token refreshed successfully. Retrying request...');
          // Update the original request's header
          err.requestOptions.headers['Authorization'] = 'Bearer $newToken';

          // Retry the request using the same Dio instance
          final response = await ApiClient.instance.fetch(err.requestOptions);
          return handler.resolve(response);
        }
      } catch (e) {
        debugPrint('Failed to refresh token: $e');
        // If refresh fails, Supabase handles signing out via AuthListenerService.
        // We just let the 401 error propagate to the UI.
      }
    }
    debugPrint('═══ DIO ERROR ═══');
    debugPrint('URL: ${err.requestOptions.uri}');
    debugPrint('TYPE: ${err.type}');
    debugPrint('MESSAGE: ${err.message}');
    if (err.response != null) {
      // debugPrint('STATUS CODE: ${err.response?.statusCode}');
      // debugPrint('DATA: ${err.response?.data}');
    }
    handler.next(err);
  }
}
