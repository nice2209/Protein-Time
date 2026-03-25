// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'intake_record.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

IntakeRecord _$IntakeRecordFromJson(Map<String, dynamic> json) {
  return _IntakeRecord.fromJson(json);
}

/// @nodoc
mixin _$IntakeRecord {
  String get id => throw _privateConstructorUsedError;
  double get intakeGram => throw _privateConstructorUsedError;
  double get proteinGram => throw _privateConstructorUsedError;
  double get calories => throw _privateConstructorUsedError;
  DateTime get intakeAt => throw _privateConstructorUsedError;
  String get source =>
      throw _privateConstructorUsedError; // 'device' | 'manual'
  DateTime get createdAt => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $IntakeRecordCopyWith<IntakeRecord> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $IntakeRecordCopyWith<$Res> {
  factory $IntakeRecordCopyWith(
          IntakeRecord value, $Res Function(IntakeRecord) then) =
      _$IntakeRecordCopyWithImpl<$Res, IntakeRecord>;
  @useResult
  $Res call(
      {String id,
      double intakeGram,
      double proteinGram,
      double calories,
      DateTime intakeAt,
      String source,
      DateTime createdAt});
}

/// @nodoc
class _$IntakeRecordCopyWithImpl<$Res, $Val extends IntakeRecord>
    implements $IntakeRecordCopyWith<$Res> {
  _$IntakeRecordCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? intakeGram = null,
    Object? proteinGram = null,
    Object? calories = null,
    Object? intakeAt = null,
    Object? source = null,
    Object? createdAt = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      intakeGram: null == intakeGram
          ? _value.intakeGram
          : intakeGram // ignore: cast_nullable_to_non_nullable
              as double,
      proteinGram: null == proteinGram
          ? _value.proteinGram
          : proteinGram // ignore: cast_nullable_to_non_nullable
              as double,
      calories: null == calories
          ? _value.calories
          : calories // ignore: cast_nullable_to_non_nullable
              as double,
      intakeAt: null == intakeAt
          ? _value.intakeAt
          : intakeAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      source: null == source
          ? _value.source
          : source // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$IntakeRecordImplCopyWith<$Res>
    implements $IntakeRecordCopyWith<$Res> {
  factory _$$IntakeRecordImplCopyWith(
          _$IntakeRecordImpl value, $Res Function(_$IntakeRecordImpl) then) =
      __$$IntakeRecordImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      double intakeGram,
      double proteinGram,
      double calories,
      DateTime intakeAt,
      String source,
      DateTime createdAt});
}

/// @nodoc
class __$$IntakeRecordImplCopyWithImpl<$Res>
    extends _$IntakeRecordCopyWithImpl<$Res, _$IntakeRecordImpl>
    implements _$$IntakeRecordImplCopyWith<$Res> {
  __$$IntakeRecordImplCopyWithImpl(
      _$IntakeRecordImpl _value, $Res Function(_$IntakeRecordImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? intakeGram = null,
    Object? proteinGram = null,
    Object? calories = null,
    Object? intakeAt = null,
    Object? source = null,
    Object? createdAt = null,
  }) {
    return _then(_$IntakeRecordImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      intakeGram: null == intakeGram
          ? _value.intakeGram
          : intakeGram // ignore: cast_nullable_to_non_nullable
              as double,
      proteinGram: null == proteinGram
          ? _value.proteinGram
          : proteinGram // ignore: cast_nullable_to_non_nullable
              as double,
      calories: null == calories
          ? _value.calories
          : calories // ignore: cast_nullable_to_non_nullable
              as double,
      intakeAt: null == intakeAt
          ? _value.intakeAt
          : intakeAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      source: null == source
          ? _value.source
          : source // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$IntakeRecordImpl implements _IntakeRecord {
  const _$IntakeRecordImpl(
      {required this.id,
      required this.intakeGram,
      required this.proteinGram,
      required this.calories,
      required this.intakeAt,
      this.source = 'manual',
      required this.createdAt});

  factory _$IntakeRecordImpl.fromJson(Map<String, dynamic> json) =>
      _$$IntakeRecordImplFromJson(json);

  @override
  final String id;
  @override
  final double intakeGram;
  @override
  final double proteinGram;
  @override
  final double calories;
  @override
  final DateTime intakeAt;
  @override
  @JsonKey()
  final String source;
// 'device' | 'manual'
  @override
  final DateTime createdAt;

  @override
  String toString() {
    return 'IntakeRecord(id: $id, intakeGram: $intakeGram, proteinGram: $proteinGram, calories: $calories, intakeAt: $intakeAt, source: $source, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$IntakeRecordImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.intakeGram, intakeGram) ||
                other.intakeGram == intakeGram) &&
            (identical(other.proteinGram, proteinGram) ||
                other.proteinGram == proteinGram) &&
            (identical(other.calories, calories) ||
                other.calories == calories) &&
            (identical(other.intakeAt, intakeAt) ||
                other.intakeAt == intakeAt) &&
            (identical(other.source, source) || other.source == source) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(runtimeType, id, intakeGram, proteinGram,
      calories, intakeAt, source, createdAt);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$IntakeRecordImplCopyWith<_$IntakeRecordImpl> get copyWith =>
      __$$IntakeRecordImplCopyWithImpl<_$IntakeRecordImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$IntakeRecordImplToJson(
      this,
    );
  }
}

abstract class _IntakeRecord implements IntakeRecord {
  const factory _IntakeRecord(
      {required final String id,
      required final double intakeGram,
      required final double proteinGram,
      required final double calories,
      required final DateTime intakeAt,
      final String source,
      required final DateTime createdAt}) = _$IntakeRecordImpl;

  factory _IntakeRecord.fromJson(Map<String, dynamic> json) =
      _$IntakeRecordImpl.fromJson;

  @override
  String get id;
  @override
  double get intakeGram;
  @override
  double get proteinGram;
  @override
  double get calories;
  @override
  DateTime get intakeAt;
  @override
  String get source;
  @override // 'device' | 'manual'
  DateTime get createdAt;
  @override
  @JsonKey(ignore: true)
  _$$IntakeRecordImplCopyWith<_$IntakeRecordImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
