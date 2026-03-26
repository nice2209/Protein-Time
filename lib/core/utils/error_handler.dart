import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';

import '../errors/app_exceptions.dart';

class ErrorHandler {
  static String getMessage(dynamic error) {
    if (error is AppException) return error.message;
    if (error is FirebaseAuthException) return _authMessage(error.code);
    if (error is FirebaseException) return '서버 오류가 발생했습니다. 잠시 후 다시 시도해주세요.';
    if (error is SocketException) return '네트워크 연결을 확인해주세요.';
    return '알 수 없는 오류가 발생했습니다.';
  }

  static String _authMessage(String? code) {
    switch (code) {
      case 'user-not-found':
        return '이메일 또는 비밀번호가 올바르지 않습니다.';
      case 'wrong-password':
        return '이메일 또는 비밀번호가 올바르지 않습니다.';
      case 'email-already-in-use':
        return '이미 사용 중인 이메일입니다.';
      case 'invalid-email':
        return '이메일 형식이 올바르지 않습니다.';
      case 'weak-password':
        return '비밀번호는 6자 이상이어야 합니다.';
      case 'too-many-requests':
        return '잠시 후 다시 시도해주세요.';
      case 'invalid-credential':
        return '이메일 또는 비밀번호가 올바르지 않습니다.';
      default:
        return '로그인에 실패했습니다.';
    }
  }
}
