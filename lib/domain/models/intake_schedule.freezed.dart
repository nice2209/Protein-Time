// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'intake_schedule.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

IntakeSchedule _$IntakeScheduleFromJson(Map<String, dynamic> json) {
  return _IntakeSchedule.fromJson(json);
}

/// @nodoc
mixin _$IntakeSchedule {
  String get id => throw _privateConstructorUsedError;
  int get hour => throw _privateConstructorUsedError;
  int get minute => throw _privateConstructorUsedError;
  bool get enabled => throw _privateConstructorUsedError;
  String? get label => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $IntakeScheduleCopyWith<IntakeSchedule> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $IntakeScheduleCopyWith<$Res> {
  factory $IntakeScheduleCopyWith(
          IntakeSchedule value, $Res Function(IntakeSchedule) then) =
      _$IntakeScheduleCopyWithImpl<$Res, IntakeSchedule>;
  @useResult
  $Res call({String id, int hour, int minute, bool enabled, String? label});
}

/// @nodoc
class _$IntakeScheduleCopyWithImpl<$Res, $Val extends IntakeSchedule>
    implements $IntakeScheduleCopyWith<$Res> {
  _$IntakeScheduleCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? hour = null,
    Object? minute = null,
    Object? enabled = null,
    Object? label = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      hour: null == hour
          ? _value.hour
          : hour // ignore: cast_nullable_to_non_nullable
              as int,
      minute: null == minute
          ? _value.minute
          : minute // ignore: cast_nullable_to_non_nullable
              as int,
      enabled: null == enabled
          ? _value.enabled
          : enabled // ignore: cast_nullable_to_non_nullable
              as bool,
      label: freezed == label
          ? _value.label
          : label // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$IntakeScheduleImplCopyWith<$Res>
    implements $IntakeScheduleCopyWith<$Res> {
  factory _$$IntakeScheduleImplCopyWith(_$IntakeScheduleImpl value,
          $Res Function(_$IntakeScheduleImpl) then) =
      __$$IntakeScheduleImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String id, int hour, int minute, bool enabled, String? label});
}

/// @nodoc
class __$$IntakeScheduleImplCopyWithImpl<$Res>
    extends _$IntakeScheduleCopyWithImpl<$Res, _$IntakeScheduleImpl>
    implements _$$IntakeScheduleImplCopyWith<$Res> {
  __$$IntakeScheduleImplCopyWithImpl(
      _$IntakeScheduleImpl _value, $Res Function(_$IntakeScheduleImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? hour = null,
    Object? minute = null,
    Object? enabled = null,
    Object? label = freezed,
  }) {
    return _then(_$IntakeScheduleImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      hour: null == hour
          ? _value.hour
          : hour // ignore: cast_nullable_to_non_nullable
              as int,
      minute: null == minute
          ? _value.minute
          : minute // ignore: cast_nullable_to_non_nullable
              as int,
      enabled: null == enabled
          ? _value.enabled
          : enabled // ignore: cast_nullable_to_non_nullable
              as bool,
      label: freezed == label
          ? _value.label
          : label // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$IntakeScheduleImpl implements _IntakeSchedule {
  const _$IntakeScheduleImpl(
      {required this.id,
      required this.hour,
      required this.minute,
      this.enabled = true,
      this.label});

  factory _$IntakeScheduleImpl.fromJson(Map<String, dynamic> json) =>
      _$$IntakeScheduleImplFromJson(json);

  @override
  final String id;
  @override
  final int hour;
  @override
  final int minute;
  @override
  @JsonKey()
  final bool enabled;
  @override
  final String? label;

  @override
  String toString() {
    return 'IntakeSchedule(id: $id, hour: $hour, minute: $minute, enabled: $enabled, label: $label)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$IntakeScheduleImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.hour, hour) || other.hour == hour) &&
            (identical(other.minute, minute) || other.minute == minute) &&
            (identical(other.enabled, enabled) || other.enabled == enabled) &&
            (identical(other.label, label) || other.label == label));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode =>
      Object.hash(runtimeType, id, hour, minute, enabled, label);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$IntakeScheduleImplCopyWith<_$IntakeScheduleImpl> get copyWith =>
      __$$IntakeScheduleImplCopyWithImpl<_$IntakeScheduleImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$IntakeScheduleImplToJson(
      this,
    );
  }
}

abstract class _IntakeSchedule implements IntakeSchedule {
  const factory _IntakeSchedule(
      {required final String id,
      required final int hour,
      required final int minute,
      final bool enabled,
      final String? label}) = _$IntakeScheduleImpl;

  factory _IntakeSchedule.fromJson(Map<String, dynamic> json) =
      _$IntakeScheduleImpl.fromJson;

  @override
  String get id;
  @override
  int get hour;
  @override
  int get minute;
  @override
  bool get enabled;
  @override
  String? get label;
  @override
  @JsonKey(ignore: true)
  _$$IntakeScheduleImplCopyWith<_$IntakeScheduleImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
