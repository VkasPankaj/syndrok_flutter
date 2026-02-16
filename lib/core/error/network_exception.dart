import 'app_exception.dart';

class NetworkException extends AppException {
  const NetworkException(super.message);
}

class UnauthorizedException extends AppException {
  const UnauthorizedException() : super('Session expired');
}

class ServerException extends AppException {
  const ServerException() : super('Server error. Please try again.');
}

class ConnectionException extends AppException {
  const ConnectionException()
      : super('No internet connection. Check your network.');
}

class UnknownException extends AppException {
  const UnknownException()
      : super('Something went wrong. Please try again.');
}
