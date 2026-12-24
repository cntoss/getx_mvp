import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:getx_mvp_template/core/network/errors/app_error.dart';

DioException _response(int status, Object? body) {
  final options = RequestOptions(path: '/x');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response<dynamic>(
      requestOptions: options,
      statusCode: status,
      data: body,
    ),
  );
}

void main() {
  test('a validation response surfaces the server message', () {
    final error = AppError.from(_response(422, {'message': 'Email taken'}));
    expect(error, isA<ApiErrorResponse>());
    expect(error.message, 'Email taken');
    expect(error.statusCode, 422);
  });

  test('field errors are used when there is no message', () {
    final error = AppError.from(
      _response(422, {
        'errors': {
          'email': ['Email is invalid'],
        },
      }),
    );
    expect(error.message, 'Email is invalid');
  });

  test('a server error never shows the raw body', () {
    final error = AppError.from(_response(500, {'message': 'SQLSTATE 42'}));
    expect(error.message, isNot(contains('SQLSTATE')));
  });

  test('timeouts and connection failures map to their own types', () {
    final options = RequestOptions(path: '/x');
    expect(
      AppError.from(
        DioException(
          requestOptions: options,
          type: DioExceptionType.receiveTimeout,
        ),
      ),
      isA<ApiNotRespondingException>(),
    );
    expect(
      AppError.from(
        DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
        ),
      ),
      isA<ApiConnectionRefusedError>(),
    );
  });

  test('anything else becomes an internal error', () {
    expect(AppError.from(const FormatException('x')), isA<InternalAppError>());
  });
}
