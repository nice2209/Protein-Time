import 'package:freezed_annotation/freezed_annotation.dart';

part 'bug_report.freezed.dart';
part 'bug_report.g.dart';

@freezed
class BugReport with _$BugReport {
  const factory BugReport({
    required String id,
    required String uid,
    required String email,
    required String displayName,
    required String category,
    required String title,
    required String description,
    required String platform,
    required String appVersion,
    String? currentScreen,
    required DateTime createdAt,
    @Default('pending') String status,
  }) = _BugReport;

  factory BugReport.fromJson(Map<String, dynamic> json) =>
      _$BugReportFromJson(json);
}

abstract class BugReportCategories {
  static const String loginAuth = '로그인/인증';
  static const String dataError = '데이터 오류';
  static const String uiError = 'UI 오류';
  static const String notificationError = '알림 오류';
  static const String etc = '기타';

  static const List<String> all = [
    loginAuth,
    dataError,
    uiError,
    notificationError,
    etc,
  ];
}
