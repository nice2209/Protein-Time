import '../constants/app_strings.dart';

class AppException implements Exception {
  final String message;
  final String? code;

  const AppException(this.message, {this.code});

  @override
  String toString() => message;
}

class AuthException extends AppException {
  const AuthException(String message, {String? code})
      : super(message, code: code);

  factory AuthException.fromFirebase(String code) {
    return switch (code) {
      'email-already-in-use' =>
        const AuthException(AppStrings.errEmailAlreadyInUse,
            code: 'email-already-in-use'),
      'wrong-password' ||
      'user-not-found' ||
      'invalid-credential' =>
        const AuthException(AppStrings.errWrongCredentials,
            code: 'wrong-password'),
      'weak-password' =>
        const AuthException(AppStrings.errWeakPassword, code: 'weak-password'),
      _ => const AuthException(AppStrings.unknownError),
    };
  }
}

class NetworkException extends AppException {
  const NetworkException()
      : super(AppStrings.networkError, code: 'network');
}

class PermissionException extends AppException {
  const PermissionException()
      : super('권한이 필요합니다. 앱 설정에서 확인해주세요.', code: 'permission');
}

class FirestoreException extends AppException {
  const FirestoreException(String message)
      : super(message, code: 'firestore');
}
