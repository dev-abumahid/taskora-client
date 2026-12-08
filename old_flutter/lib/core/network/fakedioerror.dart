import 'package:dio/dio.dart';

/// Throws a fake DioException for testing or fallback handling.
Never throwFakeDioException({
  required String path,
  int statusCode = 400,
  String message = "Invalid request payload",
  DioExceptionType type = DioExceptionType.badResponse,
}) {
  final requestOptions = RequestOptions(
    path: path,
    baseUrl: 'https://api.example.com',
    headers: {'Authorization': 'Bearer fake_token'},
    method: 'POST',
  );

  throw DioException(
    requestOptions: requestOptions,
    message: message, // Populates e.message
    type: type,
    error: 'Simulated API Exception',
    response: Response(
      requestOptions: requestOptions,
      statusCode: statusCode,
      statusMessage: 'Bad Request',
      headers: Headers.fromMap({
        'content-type': ['application/json'],
      }),
      data: {
        'success': false,
        'message': message, // Populates e.response?.data['message']
        'code': 'INVALID_INPUT',
      },
    ),
  );
}
