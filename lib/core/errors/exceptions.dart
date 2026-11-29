/// Application domain exceptions.
class CoupleException implements Exception {
  CoupleException(this.message);
  final String message;

  @override
  String toString() => message;
}

class RLSException implements Exception {
  RLSException(this.message);
  final String message;

  @override
  String toString() => message;
}

class AuthFailureException implements Exception {
  AuthFailureException(this.message);
  final String message;

  @override
  String toString() => message;
}
