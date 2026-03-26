// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ai_recommendation.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

AiRecommendation _$AiRecommendationFromJson(Map<String, dynamic> json) {
  return _AiRecommendation.fromJson(json);
}

/// @nodoc
mixin _$AiRecommendation {
  String get id => throw _privateConstructorUsedError;
  double get dailyProteinGram =>
      throw _privateConstructorUsedError; // Legacy field kept for backwards compatibility
  double get perIntakeGram => throw _privateConstructorUsedError;
  int get intakeCount =>
      throw _privateConstructorUsedError; // New fields from Firebase AI Logic response
  int get servingsPerDay => throw _privateConstructorUsedError;
  double get proteinPerServing => throw _privateConstructorUsedError;
  List<String> get tips => throw _privateConstructorUsedError;
  String get reasoning => throw _privateConstructorUsedError;
  bool get applied => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $AiRecommendationCopyWith<AiRecommendation> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AiRecommendationCopyWith<$Res> {
  factory $AiRecommendationCopyWith(
          AiRecommendation value, $Res Function(AiRecommendation) then) =
      _$AiRecommendationCopyWithImpl<$Res, AiRecommendation>;
  @useResult
  $Res call(
      {String id,
      double dailyProteinGram,
      double perIntakeGram,
      int intakeCount,
      int servingsPerDay,
      double proteinPerServing,
      List<String> tips,
      String reasoning,
      bool applied,
      DateTime createdAt});
}

/// @nodoc
class _$AiRecommendationCopyWithImpl<$Res, $Val extends AiRecommendation>
    implements $AiRecommendationCopyWith<$Res> {
  _$AiRecommendationCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? dailyProteinGram = null,
    Object? perIntakeGram = null,
    Object? intakeCount = null,
    Object? servingsPerDay = null,
    Object? proteinPerServing = null,
    Object? tips = null,
    Object? reasoning = null,
    Object? applied = null,
    Object? createdAt = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      dailyProteinGram: null == dailyProteinGram
          ? _value.dailyProteinGram
          : dailyProteinGram // ignore: cast_nullable_to_non_nullable
              as double,
      perIntakeGram: null == perIntakeGram
          ? _value.perIntakeGram
          : perIntakeGram // ignore: cast_nullable_to_non_nullable
              as double,
      intakeCount: null == intakeCount
          ? _value.intakeCount
          : intakeCount // ignore: cast_nullable_to_non_nullable
              as int,
      servingsPerDay: null == servingsPerDay
          ? _value.servingsPerDay
          : servingsPerDay // ignore: cast_nullable_to_non_nullable
              as int,
      proteinPerServing: null == proteinPerServing
          ? _value.proteinPerServing
          : proteinPerServing // ignore: cast_nullable_to_non_nullable
              as double,
      tips: null == tips
          ? _value.tips
          : tips // ignore: cast_nullable_to_non_nullable
              as List<String>,
      reasoning: null == reasoning
          ? _value.reasoning
          : reasoning // ignore: cast_nullable_to_non_nullable
              as String,
      applied: null == applied
          ? _value.applied
          : applied // ignore: cast_nullable_to_non_nullable
              as bool,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$AiRecommendationImplCopyWith<$Res>
    implements $AiRecommendationCopyWith<$Res> {
  factory _$$AiRecommendationImplCopyWith(_$AiRecommendationImpl value,
          $Res Function(_$AiRecommendationImpl) then) =
      __$$AiRecommendationImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      double dailyProteinGram,
      double perIntakeGram,
      int intakeCount,
      int servingsPerDay,
      double proteinPerServing,
      List<String> tips,
      String reasoning,
      bool applied,
      DateTime createdAt});
}

/// @nodoc
class __$$AiRecommendationImplCopyWithImpl<$Res>
    extends _$AiRecommendationCopyWithImpl<$Res, _$AiRecommendationImpl>
    implements _$$AiRecommendationImplCopyWith<$Res> {
  __$$AiRecommendationImplCopyWithImpl(_$AiRecommendationImpl _value,
      $Res Function(_$AiRecommendationImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? dailyProteinGram = null,
    Object? perIntakeGram = null,
    Object? intakeCount = null,
    Object? servingsPerDay = null,
    Object? proteinPerServing = null,
    Object? tips = null,
    Object? reasoning = null,
    Object? applied = null,
    Object? createdAt = null,
  }) {
    return _then(_$AiRecommendationImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      dailyProteinGram: null == dailyProteinGram
          ? _value.dailyProteinGram
          : dailyProteinGram // ignore: cast_nullable_to_non_nullable
              as double,
      perIntakeGram: null == perIntakeGram
          ? _value.perIntakeGram
          : perIntakeGram // ignore: cast_nullable_to_non_nullable
              as double,
      intakeCount: null == intakeCount
          ? _value.intakeCount
          : intakeCount // ignore: cast_nullable_to_non_nullable
              as int,
      servingsPerDay: null == servingsPerDay
          ? _value.servingsPerDay
          : servingsPerDay // ignore: cast_nullable_to_non_nullable
              as int,
      proteinPerServing: null == proteinPerServing
          ? _value.proteinPerServing
          : proteinPerServing // ignore: cast_nullable_to_non_nullable
              as double,
      tips: null == tips
          ? _value._tips
          : tips // ignore: cast_nullable_to_non_nullable
              as List<String>,
      reasoning: null == reasoning
          ? _value.reasoning
          : reasoning // ignore: cast_nullable_to_non_nullable
              as String,
      applied: null == applied
          ? _value.applied
          : applied // ignore: cast_nullable_to_non_nullable
              as bool,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$AiRecommendationImpl implements _AiRecommendation {
  const _$AiRecommendationImpl(
      {this.id = '',
      required this.dailyProteinGram,
      this.perIntakeGram = 0.0,
      this.intakeCount = 0,
      this.servingsPerDay = 0,
      this.proteinPerServing = 0.0,
      final List<String> tips = const [],
      required this.reasoning,
      this.applied = false,
      required this.createdAt})
      : _tips = tips;

  factory _$AiRecommendationImpl.fromJson(Map<String, dynamic> json) =>
      _$$AiRecommendationImplFromJson(json);

  @override
  @JsonKey()
  final String id;
  @override
  final double dailyProteinGram;
// Legacy field kept for backwards compatibility
  @override
  @JsonKey()
  final double perIntakeGram;
  @override
  @JsonKey()
  final int intakeCount;
// New fields from Firebase AI Logic response
  @override
  @JsonKey()
  final int servingsPerDay;
  @override
  @JsonKey()
  final double proteinPerServing;
  final List<String> _tips;
  @override
  @JsonKey()
  List<String> get tips {
    if (_tips is EqualUnmodifiableListView) return _tips;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_tips);
  }

  @override
  final String reasoning;
  @override
  @JsonKey()
  final bool applied;
  @override
  final DateTime createdAt;

  @override
  String toString() {
    return 'AiRecommendation(id: $id, dailyProteinGram: $dailyProteinGram, perIntakeGram: $perIntakeGram, intakeCount: $intakeCount, servingsPerDay: $servingsPerDay, proteinPerServing: $proteinPerServing, tips: $tips, reasoning: $reasoning, applied: $applied, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AiRecommendationImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.dailyProteinGram, dailyProteinGram) ||
                other.dailyProteinGram == dailyProteinGram) &&
            (identical(other.perIntakeGram, perIntakeGram) ||
                other.perIntakeGram == perIntakeGram) &&
            (identical(other.intakeCount, intakeCount) ||
                other.intakeCount == intakeCount) &&
            (identical(other.servingsPerDay, servingsPerDay) ||
                other.servingsPerDay == servingsPerDay) &&
            (identical(other.proteinPerServing, proteinPerServing) ||
                other.proteinPerServing == proteinPerServing) &&
            const DeepCollectionEquality().equals(other._tips, _tips) &&
            (identical(other.reasoning, reasoning) ||
                other.reasoning == reasoning) &&
            (identical(other.applied, applied) || other.applied == applied) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      dailyProteinGram,
      perIntakeGram,
      intakeCount,
      servingsPerDay,
      proteinPerServing,
      const DeepCollectionEquality().hash(_tips),
      reasoning,
      applied,
      createdAt);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$AiRecommendationImplCopyWith<_$AiRecommendationImpl> get copyWith =>
      __$$AiRecommendationImplCopyWithImpl<_$AiRecommendationImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$AiRecommendationImplToJson(
      this,
    );
  }
}

abstract class _AiRecommendation implements AiRecommendation {
  const factory _AiRecommendation(
      {final String id,
      required final double dailyProteinGram,
      final double perIntakeGram,
      final int intakeCount,
      final int servingsPerDay,
      final double proteinPerServing,
      final List<String> tips,
      required final String reasoning,
      final bool applied,
      required final DateTime createdAt}) = _$AiRecommendationImpl;

  factory _AiRecommendation.fromJson(Map<String, dynamic> json) =
      _$AiRecommendationImpl.fromJson;

  @override
  String get id;
  @override
  double get dailyProteinGram;
  @override // Legacy field kept for backwards compatibility
  double get perIntakeGram;
  @override
  int get intakeCount;
  @override // New fields from Firebase AI Logic response
  int get servingsPerDay;
  @override
  double get proteinPerServing;
  @override
  List<String> get tips;
  @override
  String get reasoning;
  @override
  bool get applied;
  @override
  DateTime get createdAt;
  @override
  @JsonKey(ignore: true)
  _$$AiRecommendationImplCopyWith<_$AiRecommendationImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
