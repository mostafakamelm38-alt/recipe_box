/// A simple exception that carries a message we can show to the user.
///
/// The service layer converts technical errors (DioException) into this, so the
/// widgets never need to know anything about HTTP, status codes or timeouts.
class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}
