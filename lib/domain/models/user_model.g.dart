// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$UserModelImpl _$$UserModelImplFromJson(Map<String, dynamic> json) =>
    _$UserModelImpl(
      id: json['id'] as String,
      email: json['email'] as String,
      displayName: json['displayName'] as String,
      authProvider: json['authProvider'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      isOnboarded: json['isOnboarded'] as bool? ?? false,
      fcmToken: json['fcmToken'] as String?,
      profile: json['profile'] == null
          ? null
          : UserProfile.fromJson(json['profile'] as Map<String, dynamic>),
      settings: json['settings'] == null
          ? null
          : UserSettings.fromJson(json['settings'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$$UserModelImplToJson(_$UserModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'email': instance.email,
      'displayName': instance.displayName,
      'authProvider': instance.authProvider,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'isOnboarded': instance.isOnboarded,
      'fcmToken': instance.fcmToken,
      'profile': instance.profile,
      'settings': instance.settings,
    };

_$UserProfileImpl _$$UserProfileImplFromJson(Map<String, dynamic> json) =>
    _$UserProfileImpl(
      height: (json['height'] as num).toDouble(),
      weight: (json['weight'] as num).toDouble(),
      muscleMass: (json['muscleMass'] as num?)?.toDouble(),
      age: (json['age'] as num).toInt(),
      purpose: json['purpose'] as String,
      dailyIntakeCount: (json['dailyIntakeCount'] as num?)?.toInt() ?? 3,
    );

Map<String, dynamic> _$$UserProfileImplToJson(_$UserProfileImpl instance) =>
    <String, dynamic>{
      'height': instance.height,
      'weight': instance.weight,
      'muscleMass': instance.muscleMass,
      'age': instance.age,
      'purpose': instance.purpose,
      'dailyIntakeCount': instance.dailyIntakeCount,
    };

_$UserSettingsImpl _$$UserSettingsImplFromJson(Map<String, dynamic> json) =>
    _$UserSettingsImpl(
      targetProteinGram:
          (json['targetProteinGram'] as num?)?.toDouble() ?? 90.0,
      dispenseAmountGram:
          (json['dispenseAmountGram'] as num?)?.toDouble() ?? 30.0,
      proteinInfo:
          ProteinInfo.fromJson(json['proteinInfo'] as Map<String, dynamic>),
      intakeSchedules: (json['intakeSchedules'] as List<dynamic>?)
              ?.map((e) => IntakeSchedule.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      notificationEnabled: json['notificationEnabled'] as bool? ?? true,
      lowStockAlertEnabled: json['lowStockAlertEnabled'] as bool? ?? true,
    );

Map<String, dynamic> _$$UserSettingsImplToJson(_$UserSettingsImpl instance) =>
    <String, dynamic>{
      'targetProteinGram': instance.targetProteinGram,
      'dispenseAmountGram': instance.dispenseAmountGram,
      'proteinInfo': instance.proteinInfo,
      'intakeSchedules': instance.intakeSchedules,
      'notificationEnabled': instance.notificationEnabled,
      'lowStockAlertEnabled': instance.lowStockAlertEnabled,
    };
