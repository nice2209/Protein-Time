// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

UserModel _$UserModelFromJson(Map<String, dynamic> json) {
  return _UserModel.fromJson(json);
}

/// @nodoc
mixin _$UserModel {
  String get id => throw _privateConstructorUsedError;
  String get email => throw _privateConstructorUsedError;
  String get displayName => throw _privateConstructorUsedError;
  String get authProvider =>
      throw _privateConstructorUsedError; // 'email' | 'kakao'
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime get updatedAt => throw _privateConstructorUsedError;
  bool get isOnboarded => throw _privateConstructorUsedError;
  String? get fcmToken => throw _privateConstructorUsedError;
  UserProfile? get profile => throw _privateConstructorUsedError;
  UserSettings? get settings => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $UserModelCopyWith<UserModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $UserModelCopyWith<$Res> {
  factory $UserModelCopyWith(UserModel value, $Res Function(UserModel) then) =
      _$UserModelCopyWithImpl<$Res, UserModel>;
  @useResult
  $Res call(
      {String id,
      String email,
      String displayName,
      String authProvider,
      DateTime createdAt,
      DateTime updatedAt,
      bool isOnboarded,
      String? fcmToken,
      UserProfile? profile,
      UserSettings? settings});

  $UserProfileCopyWith<$Res>? get profile;
  $UserSettingsCopyWith<$Res>? get settings;
}

/// @nodoc
class _$UserModelCopyWithImpl<$Res, $Val extends UserModel>
    implements $UserModelCopyWith<$Res> {
  _$UserModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? email = null,
    Object? displayName = null,
    Object? authProvider = null,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? isOnboarded = null,
    Object? fcmToken = freezed,
    Object? profile = freezed,
    Object? settings = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      email: null == email
          ? _value.email
          : email // ignore: cast_nullable_to_non_nullable
              as String,
      displayName: null == displayName
          ? _value.displayName
          : displayName // ignore: cast_nullable_to_non_nullable
              as String,
      authProvider: null == authProvider
          ? _value.authProvider
          : authProvider // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      isOnboarded: null == isOnboarded
          ? _value.isOnboarded
          : isOnboarded // ignore: cast_nullable_to_non_nullable
              as bool,
      fcmToken: freezed == fcmToken
          ? _value.fcmToken
          : fcmToken // ignore: cast_nullable_to_non_nullable
              as String?,
      profile: freezed == profile
          ? _value.profile
          : profile // ignore: cast_nullable_to_non_nullable
              as UserProfile?,
      settings: freezed == settings
          ? _value.settings
          : settings // ignore: cast_nullable_to_non_nullable
              as UserSettings?,
    ) as $Val);
  }

  @override
  @pragma('vm:prefer-inline')
  $UserProfileCopyWith<$Res>? get profile {
    if (_value.profile == null) {
      return null;
    }

    return $UserProfileCopyWith<$Res>(_value.profile!, (value) {
      return _then(_value.copyWith(profile: value) as $Val);
    });
  }

  @override
  @pragma('vm:prefer-inline')
  $UserSettingsCopyWith<$Res>? get settings {
    if (_value.settings == null) {
      return null;
    }

    return $UserSettingsCopyWith<$Res>(_value.settings!, (value) {
      return _then(_value.copyWith(settings: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$UserModelImplCopyWith<$Res>
    implements $UserModelCopyWith<$Res> {
  factory _$$UserModelImplCopyWith(
          _$UserModelImpl value, $Res Function(_$UserModelImpl) then) =
      __$$UserModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String email,
      String displayName,
      String authProvider,
      DateTime createdAt,
      DateTime updatedAt,
      bool isOnboarded,
      String? fcmToken,
      UserProfile? profile,
      UserSettings? settings});

  @override
  $UserProfileCopyWith<$Res>? get profile;
  @override
  $UserSettingsCopyWith<$Res>? get settings;
}

/// @nodoc
class __$$UserModelImplCopyWithImpl<$Res>
    extends _$UserModelCopyWithImpl<$Res, _$UserModelImpl>
    implements _$$UserModelImplCopyWith<$Res> {
  __$$UserModelImplCopyWithImpl(
      _$UserModelImpl _value, $Res Function(_$UserModelImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? email = null,
    Object? displayName = null,
    Object? authProvider = null,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? isOnboarded = null,
    Object? fcmToken = freezed,
    Object? profile = freezed,
    Object? settings = freezed,
  }) {
    return _then(_$UserModelImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      email: null == email
          ? _value.email
          : email // ignore: cast_nullable_to_non_nullable
              as String,
      displayName: null == displayName
          ? _value.displayName
          : displayName // ignore: cast_nullable_to_non_nullable
              as String,
      authProvider: null == authProvider
          ? _value.authProvider
          : authProvider // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      isOnboarded: null == isOnboarded
          ? _value.isOnboarded
          : isOnboarded // ignore: cast_nullable_to_non_nullable
              as bool,
      fcmToken: freezed == fcmToken
          ? _value.fcmToken
          : fcmToken // ignore: cast_nullable_to_non_nullable
              as String?,
      profile: freezed == profile
          ? _value.profile
          : profile // ignore: cast_nullable_to_non_nullable
              as UserProfile?,
      settings: freezed == settings
          ? _value.settings
          : settings // ignore: cast_nullable_to_non_nullable
              as UserSettings?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$UserModelImpl implements _UserModel {
  const _$UserModelImpl(
      {required this.id,
      required this.email,
      required this.displayName,
      required this.authProvider,
      required this.createdAt,
      required this.updatedAt,
      this.isOnboarded = false,
      this.fcmToken,
      this.profile = null,
      this.settings = null});

  factory _$UserModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$UserModelImplFromJson(json);

  @override
  final String id;
  @override
  final String email;
  @override
  final String displayName;
  @override
  final String authProvider;
// 'email' | 'kakao'
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  @override
  @JsonKey()
  final bool isOnboarded;
  @override
  final String? fcmToken;
  @override
  @JsonKey()
  final UserProfile? profile;
  @override
  @JsonKey()
  final UserSettings? settings;

  @override
  String toString() {
    return 'UserModel(id: $id, email: $email, displayName: $displayName, authProvider: $authProvider, createdAt: $createdAt, updatedAt: $updatedAt, isOnboarded: $isOnboarded, fcmToken: $fcmToken, profile: $profile, settings: $settings)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$UserModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.displayName, displayName) ||
                other.displayName == displayName) &&
            (identical(other.authProvider, authProvider) ||
                other.authProvider == authProvider) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            (identical(other.isOnboarded, isOnboarded) ||
                other.isOnboarded == isOnboarded) &&
            (identical(other.fcmToken, fcmToken) ||
                other.fcmToken == fcmToken) &&
            (identical(other.profile, profile) || other.profile == profile) &&
            (identical(other.settings, settings) ||
                other.settings == settings));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      email,
      displayName,
      authProvider,
      createdAt,
      updatedAt,
      isOnboarded,
      fcmToken,
      profile,
      settings);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$UserModelImplCopyWith<_$UserModelImpl> get copyWith =>
      __$$UserModelImplCopyWithImpl<_$UserModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$UserModelImplToJson(
      this,
    );
  }
}

abstract class _UserModel implements UserModel {
  const factory _UserModel(
      {required final String id,
      required final String email,
      required final String displayName,
      required final String authProvider,
      required final DateTime createdAt,
      required final DateTime updatedAt,
      final bool isOnboarded,
      final String? fcmToken,
      final UserProfile? profile,
      final UserSettings? settings}) = _$UserModelImpl;

  factory _UserModel.fromJson(Map<String, dynamic> json) =
      _$UserModelImpl.fromJson;

  @override
  String get id;
  @override
  String get email;
  @override
  String get displayName;
  @override
  String get authProvider;
  @override // 'email' | 'kakao'
  DateTime get createdAt;
  @override
  DateTime get updatedAt;
  @override
  bool get isOnboarded;
  @override
  String? get fcmToken;
  @override
  UserProfile? get profile;
  @override
  UserSettings? get settings;
  @override
  @JsonKey(ignore: true)
  _$$UserModelImplCopyWith<_$UserModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

UserProfile _$UserProfileFromJson(Map<String, dynamic> json) {
  return _UserProfile.fromJson(json);
}

/// @nodoc
mixin _$UserProfile {
  double get height => throw _privateConstructorUsedError;
  double get weight => throw _privateConstructorUsedError;
  double? get muscleMass => throw _privateConstructorUsedError;
  int get age => throw _privateConstructorUsedError;
  String get purpose =>
      throw _privateConstructorUsedError; // 'muscle_gain' | 'diet' | 'health' | 'recovery' | 'etc'
  int get dailyIntakeCount => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $UserProfileCopyWith<UserProfile> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $UserProfileCopyWith<$Res> {
  factory $UserProfileCopyWith(
          UserProfile value, $Res Function(UserProfile) then) =
      _$UserProfileCopyWithImpl<$Res, UserProfile>;
  @useResult
  $Res call(
      {double height,
      double weight,
      double? muscleMass,
      int age,
      String purpose,
      int dailyIntakeCount});
}

/// @nodoc
class _$UserProfileCopyWithImpl<$Res, $Val extends UserProfile>
    implements $UserProfileCopyWith<$Res> {
  _$UserProfileCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? height = null,
    Object? weight = null,
    Object? muscleMass = freezed,
    Object? age = null,
    Object? purpose = null,
    Object? dailyIntakeCount = null,
  }) {
    return _then(_value.copyWith(
      height: null == height
          ? _value.height
          : height // ignore: cast_nullable_to_non_nullable
              as double,
      weight: null == weight
          ? _value.weight
          : weight // ignore: cast_nullable_to_non_nullable
              as double,
      muscleMass: freezed == muscleMass
          ? _value.muscleMass
          : muscleMass // ignore: cast_nullable_to_non_nullable
              as double?,
      age: null == age
          ? _value.age
          : age // ignore: cast_nullable_to_non_nullable
              as int,
      purpose: null == purpose
          ? _value.purpose
          : purpose // ignore: cast_nullable_to_non_nullable
              as String,
      dailyIntakeCount: null == dailyIntakeCount
          ? _value.dailyIntakeCount
          : dailyIntakeCount // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$UserProfileImplCopyWith<$Res>
    implements $UserProfileCopyWith<$Res> {
  factory _$$UserProfileImplCopyWith(
          _$UserProfileImpl value, $Res Function(_$UserProfileImpl) then) =
      __$$UserProfileImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {double height,
      double weight,
      double? muscleMass,
      int age,
      String purpose,
      int dailyIntakeCount});
}

/// @nodoc
class __$$UserProfileImplCopyWithImpl<$Res>
    extends _$UserProfileCopyWithImpl<$Res, _$UserProfileImpl>
    implements _$$UserProfileImplCopyWith<$Res> {
  __$$UserProfileImplCopyWithImpl(
      _$UserProfileImpl _value, $Res Function(_$UserProfileImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? height = null,
    Object? weight = null,
    Object? muscleMass = freezed,
    Object? age = null,
    Object? purpose = null,
    Object? dailyIntakeCount = null,
  }) {
    return _then(_$UserProfileImpl(
      height: null == height
          ? _value.height
          : height // ignore: cast_nullable_to_non_nullable
              as double,
      weight: null == weight
          ? _value.weight
          : weight // ignore: cast_nullable_to_non_nullable
              as double,
      muscleMass: freezed == muscleMass
          ? _value.muscleMass
          : muscleMass // ignore: cast_nullable_to_non_nullable
              as double?,
      age: null == age
          ? _value.age
          : age // ignore: cast_nullable_to_non_nullable
              as int,
      purpose: null == purpose
          ? _value.purpose
          : purpose // ignore: cast_nullable_to_non_nullable
              as String,
      dailyIntakeCount: null == dailyIntakeCount
          ? _value.dailyIntakeCount
          : dailyIntakeCount // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$UserProfileImpl implements _UserProfile {
  const _$UserProfileImpl(
      {required this.height,
      required this.weight,
      this.muscleMass,
      required this.age,
      required this.purpose,
      this.dailyIntakeCount = 3});

  factory _$UserProfileImpl.fromJson(Map<String, dynamic> json) =>
      _$$UserProfileImplFromJson(json);

  @override
  final double height;
  @override
  final double weight;
  @override
  final double? muscleMass;
  @override
  final int age;
  @override
  final String purpose;
// 'muscle_gain' | 'diet' | 'health' | 'recovery' | 'etc'
  @override
  @JsonKey()
  final int dailyIntakeCount;

  @override
  String toString() {
    return 'UserProfile(height: $height, weight: $weight, muscleMass: $muscleMass, age: $age, purpose: $purpose, dailyIntakeCount: $dailyIntakeCount)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$UserProfileImpl &&
            (identical(other.height, height) || other.height == height) &&
            (identical(other.weight, weight) || other.weight == weight) &&
            (identical(other.muscleMass, muscleMass) ||
                other.muscleMass == muscleMass) &&
            (identical(other.age, age) || other.age == age) &&
            (identical(other.purpose, purpose) || other.purpose == purpose) &&
            (identical(other.dailyIntakeCount, dailyIntakeCount) ||
                other.dailyIntakeCount == dailyIntakeCount));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType, height, weight, muscleMass, age, purpose, dailyIntakeCount);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$UserProfileImplCopyWith<_$UserProfileImpl> get copyWith =>
      __$$UserProfileImplCopyWithImpl<_$UserProfileImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$UserProfileImplToJson(
      this,
    );
  }
}

abstract class _UserProfile implements UserProfile {
  const factory _UserProfile(
      {required final double height,
      required final double weight,
      final double? muscleMass,
      required final int age,
      required final String purpose,
      final int dailyIntakeCount}) = _$UserProfileImpl;

  factory _UserProfile.fromJson(Map<String, dynamic> json) =
      _$UserProfileImpl.fromJson;

  @override
  double get height;
  @override
  double get weight;
  @override
  double? get muscleMass;
  @override
  int get age;
  @override
  String get purpose;
  @override // 'muscle_gain' | 'diet' | 'health' | 'recovery' | 'etc'
  int get dailyIntakeCount;
  @override
  @JsonKey(ignore: true)
  _$$UserProfileImplCopyWith<_$UserProfileImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

UserSettings _$UserSettingsFromJson(Map<String, dynamic> json) {
  return _UserSettings.fromJson(json);
}

/// @nodoc
mixin _$UserSettings {
  double get targetProteinGram => throw _privateConstructorUsedError;
  double get dispenseAmountGram => throw _privateConstructorUsedError;
  ProteinInfo get proteinInfo => throw _privateConstructorUsedError;
  List<IntakeSchedule> get intakeSchedules =>
      throw _privateConstructorUsedError;
  bool get notificationEnabled => throw _privateConstructorUsedError;
  bool get lowStockAlertEnabled => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $UserSettingsCopyWith<UserSettings> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $UserSettingsCopyWith<$Res> {
  factory $UserSettingsCopyWith(
          UserSettings value, $Res Function(UserSettings) then) =
      _$UserSettingsCopyWithImpl<$Res, UserSettings>;
  @useResult
  $Res call(
      {double targetProteinGram,
      double dispenseAmountGram,
      ProteinInfo proteinInfo,
      List<IntakeSchedule> intakeSchedules,
      bool notificationEnabled,
      bool lowStockAlertEnabled});

  $ProteinInfoCopyWith<$Res> get proteinInfo;
}

/// @nodoc
class _$UserSettingsCopyWithImpl<$Res, $Val extends UserSettings>
    implements $UserSettingsCopyWith<$Res> {
  _$UserSettingsCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? targetProteinGram = null,
    Object? dispenseAmountGram = null,
    Object? proteinInfo = null,
    Object? intakeSchedules = null,
    Object? notificationEnabled = null,
    Object? lowStockAlertEnabled = null,
  }) {
    return _then(_value.copyWith(
      targetProteinGram: null == targetProteinGram
          ? _value.targetProteinGram
          : targetProteinGram // ignore: cast_nullable_to_non_nullable
              as double,
      dispenseAmountGram: null == dispenseAmountGram
          ? _value.dispenseAmountGram
          : dispenseAmountGram // ignore: cast_nullable_to_non_nullable
              as double,
      proteinInfo: null == proteinInfo
          ? _value.proteinInfo
          : proteinInfo // ignore: cast_nullable_to_non_nullable
              as ProteinInfo,
      intakeSchedules: null == intakeSchedules
          ? _value.intakeSchedules
          : intakeSchedules // ignore: cast_nullable_to_non_nullable
              as List<IntakeSchedule>,
      notificationEnabled: null == notificationEnabled
          ? _value.notificationEnabled
          : notificationEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
      lowStockAlertEnabled: null == lowStockAlertEnabled
          ? _value.lowStockAlertEnabled
          : lowStockAlertEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
    ) as $Val);
  }

  @override
  @pragma('vm:prefer-inline')
  $ProteinInfoCopyWith<$Res> get proteinInfo {
    return $ProteinInfoCopyWith<$Res>(_value.proteinInfo, (value) {
      return _then(_value.copyWith(proteinInfo: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$UserSettingsImplCopyWith<$Res>
    implements $UserSettingsCopyWith<$Res> {
  factory _$$UserSettingsImplCopyWith(
          _$UserSettingsImpl value, $Res Function(_$UserSettingsImpl) then) =
      __$$UserSettingsImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {double targetProteinGram,
      double dispenseAmountGram,
      ProteinInfo proteinInfo,
      List<IntakeSchedule> intakeSchedules,
      bool notificationEnabled,
      bool lowStockAlertEnabled});

  @override
  $ProteinInfoCopyWith<$Res> get proteinInfo;
}

/// @nodoc
class __$$UserSettingsImplCopyWithImpl<$Res>
    extends _$UserSettingsCopyWithImpl<$Res, _$UserSettingsImpl>
    implements _$$UserSettingsImplCopyWith<$Res> {
  __$$UserSettingsImplCopyWithImpl(
      _$UserSettingsImpl _value, $Res Function(_$UserSettingsImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? targetProteinGram = null,
    Object? dispenseAmountGram = null,
    Object? proteinInfo = null,
    Object? intakeSchedules = null,
    Object? notificationEnabled = null,
    Object? lowStockAlertEnabled = null,
  }) {
    return _then(_$UserSettingsImpl(
      targetProteinGram: null == targetProteinGram
          ? _value.targetProteinGram
          : targetProteinGram // ignore: cast_nullable_to_non_nullable
              as double,
      dispenseAmountGram: null == dispenseAmountGram
          ? _value.dispenseAmountGram
          : dispenseAmountGram // ignore: cast_nullable_to_non_nullable
              as double,
      proteinInfo: null == proteinInfo
          ? _value.proteinInfo
          : proteinInfo // ignore: cast_nullable_to_non_nullable
              as ProteinInfo,
      intakeSchedules: null == intakeSchedules
          ? _value._intakeSchedules
          : intakeSchedules // ignore: cast_nullable_to_non_nullable
              as List<IntakeSchedule>,
      notificationEnabled: null == notificationEnabled
          ? _value.notificationEnabled
          : notificationEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
      lowStockAlertEnabled: null == lowStockAlertEnabled
          ? _value.lowStockAlertEnabled
          : lowStockAlertEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$UserSettingsImpl implements _UserSettings {
  const _$UserSettingsImpl(
      {this.targetProteinGram = 90.0,
      this.dispenseAmountGram = 30.0,
      required this.proteinInfo,
      final List<IntakeSchedule> intakeSchedules = const [],
      this.notificationEnabled = true,
      this.lowStockAlertEnabled = true})
      : _intakeSchedules = intakeSchedules;

  factory _$UserSettingsImpl.fromJson(Map<String, dynamic> json) =>
      _$$UserSettingsImplFromJson(json);

  @override
  @JsonKey()
  final double targetProteinGram;
  @override
  @JsonKey()
  final double dispenseAmountGram;
  @override
  final ProteinInfo proteinInfo;
  final List<IntakeSchedule> _intakeSchedules;
  @override
  @JsonKey()
  List<IntakeSchedule> get intakeSchedules {
    if (_intakeSchedules is EqualUnmodifiableListView) return _intakeSchedules;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_intakeSchedules);
  }

  @override
  @JsonKey()
  final bool notificationEnabled;
  @override
  @JsonKey()
  final bool lowStockAlertEnabled;

  @override
  String toString() {
    return 'UserSettings(targetProteinGram: $targetProteinGram, dispenseAmountGram: $dispenseAmountGram, proteinInfo: $proteinInfo, intakeSchedules: $intakeSchedules, notificationEnabled: $notificationEnabled, lowStockAlertEnabled: $lowStockAlertEnabled)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$UserSettingsImpl &&
            (identical(other.targetProteinGram, targetProteinGram) ||
                other.targetProteinGram == targetProteinGram) &&
            (identical(other.dispenseAmountGram, dispenseAmountGram) ||
                other.dispenseAmountGram == dispenseAmountGram) &&
            (identical(other.proteinInfo, proteinInfo) ||
                other.proteinInfo == proteinInfo) &&
            const DeepCollectionEquality()
                .equals(other._intakeSchedules, _intakeSchedules) &&
            (identical(other.notificationEnabled, notificationEnabled) ||
                other.notificationEnabled == notificationEnabled) &&
            (identical(other.lowStockAlertEnabled, lowStockAlertEnabled) ||
                other.lowStockAlertEnabled == lowStockAlertEnabled));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      targetProteinGram,
      dispenseAmountGram,
      proteinInfo,
      const DeepCollectionEquality().hash(_intakeSchedules),
      notificationEnabled,
      lowStockAlertEnabled);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$UserSettingsImplCopyWith<_$UserSettingsImpl> get copyWith =>
      __$$UserSettingsImplCopyWithImpl<_$UserSettingsImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$UserSettingsImplToJson(
      this,
    );
  }
}

abstract class _UserSettings implements UserSettings {
  const factory _UserSettings(
      {final double targetProteinGram,
      final double dispenseAmountGram,
      required final ProteinInfo proteinInfo,
      final List<IntakeSchedule> intakeSchedules,
      final bool notificationEnabled,
      final bool lowStockAlertEnabled}) = _$UserSettingsImpl;

  factory _UserSettings.fromJson(Map<String, dynamic> json) =
      _$UserSettingsImpl.fromJson;

  @override
  double get targetProteinGram;
  @override
  double get dispenseAmountGram;
  @override
  ProteinInfo get proteinInfo;
  @override
  List<IntakeSchedule> get intakeSchedules;
  @override
  bool get notificationEnabled;
  @override
  bool get lowStockAlertEnabled;
  @override
  @JsonKey(ignore: true)
  _$$UserSettingsImplCopyWith<_$UserSettingsImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
