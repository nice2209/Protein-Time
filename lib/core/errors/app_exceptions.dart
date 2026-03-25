import '../constants/app_strings.dart';

class AppException implements Exception {
  final String message;
  const AppException(this.message);

  @override
  String toString() => message;
}

class AuthException extends AppException {
  const AuthException(super.message);

  factory AuthException.fromFirebase(String code) {
    return switch (code) {
      'email-already-in-use' => const AuthException(AppStrings.errEmailAlreadyInUse),
      'wrong-password' || 'user-not-found' || 'invalid-credential' =>
        const AuthException(AppStrings.errWrongCredentials),
      'weak-password' => const AuthException(AppStrings.errWeakPassword),
      _ => const AuthException(AppStrings.unknownError),
    };
  }
}

class NetworkException extends AppException {
  const NetworkException() : super(AppStrings.networkError);
}
