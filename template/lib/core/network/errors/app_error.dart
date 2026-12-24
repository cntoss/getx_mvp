import 'package:dio/dio.dart';
import 'package:getx_mvp_template/core/network/api_envelope.dart';

/// Base class for every error the data layer hands to a controller.
abstract class AppError implements Exception {
  const AppError(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  /// Maps anything thrown below the repository to a typed, user-safe error.
  static AppError from(Object error) {
    if (error is AppError) return error;
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return const ApiNotRespondingException();
        case DioExceptionType.connectionError:
          return const ApiConnectionRefusedError();
        case DioExceptionType.badResponse:
          final status = error.response?.statusCode;
          if (status != null && status >= 500) {
            return ApiErrorResponse(
              'Something went wrong. Please try again later.',
              statusCode: status,
            );
          }
          return ApiErrorResponse(
            ApiEnvelope.errorMessage(error.response?.data) ??
                'Request failed. Please try again.',
            statusCode: status,
          );
        default:
          return const InternalAppError();
      }
    }
    return const InternalAppError();
  }

  @override
  String toString() => '$runtimeType($statusCode): $message';
}

/// The server answered with an error status.
class ApiErrorResponse extends AppError {
  const ApiErrorResponse(super.message, {super.statusCode});
}

/// Something unexpected inside the app, such as a parsing failure.
class InternalAppError extends AppError {
  const InternalAppError([
    super.message = 'Something went wrong. Please try again.',
  ]);
}

/// The network is unreachable.
class ApiConnectionRefusedError extends AppError {
  const ApiConnectionRefusedError([
    super.message = 'No internet connection. Please check your network.',
  ]);
}

/// The request timed out.
class ApiNotRespondingException extends AppError {
  const ApiNotRespondingException([
    super.message = 'Server is not responding. Please try again.',
  ]);
}
