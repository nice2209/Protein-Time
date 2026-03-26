import 'package:freezed_annotation/freezed_annotation.dart';
import 'intake_schedule.dart';
import 'protein_info.dart';

part 'user_model.freezed.dart';
part 'user_model.g.dart';

@freezed
class UserModel with _$UserModel {
  const factory UserModel({
    required String id,
    required String email,
    required String displayName,
    required String authProvider, // 'email' | 'google'
    required DateTime createdAt,
    required DateTime updatedAt,
    @Default(false) bool isOnboarded,
    String? fcmToken,
    @Default(null) UserProfile? profile,
    @Default(null) UserSettings? settings,
  }) = _UserModel;

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);
}

@freezed
class UserProfile with _$UserProfile {
  const factory UserProfile({
    required double height,
    required double weight,
    double? muscleMass,
    required int age,
    required String purpose, // 'muscle_gain' | 'diet' | 'health' | 'recovery' | 'etc'
    @Default(3) int dailyIntakeCount,
  }) = _UserProfile;

  factory UserProfile.fromJson(Map<String, dynamic> json) =>
      _$UserProfileFromJson(json);
}

@freezed
class UserSettings with _$UserSettings {
  const factory UserSettings({
    @Default(90.0) double targetProteinGram,
    @Default(30.0) double dispenseAmountGram,
    required ProteinInfo proteinInfo,
    @Default([]) List<IntakeSchedule> intakeSchedules,
    @Default(true) bool notificationEnabled,
    @Default(true) bool lowStockAlertEnabled,
  }) = _UserSettings;

  factory UserSettings.fromJson(Map<String, dynamic> json) =>
      _$UserSettingsFromJson(json);
}
