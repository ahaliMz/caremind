import 'package:dio/dio.dart';

/// What went wrong, in terms the UI can act on. Repositories convert every
/// exception into one of these; raw exceptions never reach a screen.
sealed class Failure {
  const Failure();

  /// Maps a Dio error (or any other error) to a failure.
  factory Failure.from(Object error) {
    if (error is Failure) return error;
    if (error is! DioException) return const UnknownFailure();
    switch (error.type) {
      case DioExceptionType.connectionError:
        return const OfflineFailure();
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const TimeoutFailure();
      case DioExceptionType.badResponse:
        final status = error.response?.statusCode ?? 0;
        if (status == 401) return const UnauthorizedFailure();
        if (status == 403) return const ForbiddenFailure();
        if (status == 404) return const NotFoundFailure();
        if (status == 429) return const RateLimitedFailure();
        if (status >= 500) return ServerFailure(status);
        return RequestFailure(status, _serverMessage(error.response?.data));
      case DioExceptionType.cancel:
        return const CancelledFailure();
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return const UnknownFailure();
    }
  }

  static String? _serverMessage(Object? data) {
    if (data is Map && data['error'] is String) return data['error'] as String;
    return null;
  }

  /// True when the request never reached the server and may work later.
  bool get isConnectivity => this is OfflineFailure || this is TimeoutFailure;
}

/// No network connection.
final class OfflineFailure extends Failure {
  const OfflineFailure();
}

/// The server did not answer in time (for example while it is waking up).
final class TimeoutFailure extends Failure {
  const TimeoutFailure();
}

/// The session ended; the person has to sign in again.
final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure();
}

final class ForbiddenFailure extends Failure {
  const ForbiddenFailure();
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure();
}

final class RateLimitedFailure extends Failure {
  const RateLimitedFailure();
}

/// The server failed (5xx).
final class ServerFailure extends Failure {
  const ServerFailure(this.statusCode);
  final int statusCode;
}

/// The server rejected the request (4xx), optionally with its own message.
final class RequestFailure extends Failure {
  const RequestFailure(this.statusCode, this.message);
  final int statusCode;
  final String? message;
}

/// The response could not be read.
final class BadResponseFailure extends Failure {
  const BadResponseFailure();
}

final class CancelledFailure extends Failure {
  const CancelledFailure();
}

final class UnknownFailure extends Failure {
  const UnknownFailure();
}
