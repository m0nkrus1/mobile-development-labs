sealed class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

class NoConnectionException extends ApiException {
  const NoConnectionException() : super('No connection');
}

class UnauthorizedException extends ApiException {
  const UnauthorizedException() : super('Unauthorized');
}

class NotFoundException extends ApiException {
  const NotFoundException() : super('Not found');
}

class ServerException extends ApiException {
  const ServerException(this.status) : super('Server error');

  final int status;
}

class BadResponseException extends ApiException {
  const BadResponseException(super.message);
}
