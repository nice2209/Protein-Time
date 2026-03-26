// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bug_report.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$BugReportImpl _$$BugReportImplFromJson(Map<String, dynamic> json) =>
    _$BugReportImpl(
      id: json['id'] as String,
      uid: json['uid'] as String,
      email: json['email'] as String,
      displayName: json['displayName'] as String,
      category: json['category'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      platform: json['platform'] as String,
      appVersion: json['appVersion'] as String,
      currentScreen: json['currentScreen'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      status: json['status'] as String? ?? 'pending',
    );

Map<String, dynamic> _$$BugReportImplToJson(_$BugReportImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'uid': instance.uid,
      'email': instance.email,
      'displayName': instance.displayName,
      'category': instance.category,
      'title': instance.title,
      'description': instance.description,
      'platform': instance.platform,
      'appVersion': instance.appVersion,
      'currentScreen': instance.currentScreen,
      'createdAt': instance.createdAt.toIso8601String(),
      'status': instance.status,
    };
