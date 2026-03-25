import '../constants/app_strings.dart';

class Validators {
  static String? required(String? value) {
    if (value == null || value.trim().isEmpty) return AppStrings.errRequired;
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return AppStrings.errRequired;
    final regex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!regex.hasMatch(value.trim())) return '올바른 이메일 형식을 입력해주세요';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.trim().isEmpty) return AppStrings.errRequired;
    if (value.length < 6) return AppStrings.errWeakPassword;
    return null;
  }

  static String? passwordConfirm(String? value, String original) {
    if (value == null || value.trim().isEmpty) return AppStrings.errRequired;
    if (value != original) return AppStrings.errPasswordMismatch;
    return null;
  }

  static String? height(String? value) {
    if (value == null || value.trim().isEmpty) return AppStrings.errRequired;
    final v = double.tryParse(value);
    if (v == null || v < 100 || v > 250) return AppStrings.errOutOfRange;
    return null;
  }

  static String? weight(String? value) {
    if (value == null || value.trim().isEmpty) return AppStrings.errRequired;
    final v = double.tryParse(value);
    if (v == null || v < 20 || v > 300) return AppStrings.errOutOfRange;
    return null;
  }

  static String? muscleMass(String? value) {
    if (value == null || value.trim().isEmpty) return null; // 선택 입력
    final v = double.tryParse(value);
    if (v == null || v < 10 || v > 100) return AppStrings.errOutOfRange;
    return null;
  }

  static String? age(String? value) {
    if (value == null || value.trim().isEmpty) return AppStrings.errRequired;
    final v = int.tryParse(value);
    if (v == null || v < 10 || v > 120) return AppStrings.errOutOfRange;
    return null;
  }

  static String? positiveDouble(String? value, {String? fieldName}) {
    if (value == null || value.trim().isEmpty) return AppStrings.errRequired;
    final v = double.tryParse(value);
    if (v == null || v <= 0) return AppStrings.errOutOfRange;
    return null;
  }

  static String? intakeCount(String? value) {
    if (value == null || value.trim().isEmpty) return AppStrings.errRequired;
    final v = int.tryParse(value);
    if (v == null || v < 1 || v > 10) return AppStrings.errOutOfRange;
    return null;
  }
}
