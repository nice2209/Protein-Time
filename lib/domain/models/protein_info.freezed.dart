// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'protein_info.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

ProteinInfo _$ProteinInfoFromJson(Map<String, dynamic> json) {
  return _ProteinInfo.fromJson(json);
}

/// @nodoc
mixin _$ProteinInfo {
  double get servingSizeGram =>
      throw _privateConstructorUsedError; // 1스쿱 용량 (g)
  double get proteinPerServing =>
      throw _privateConstructorUsedError; // 1스쿱당 단백질 (g)
  double get caloriesPerServing => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $ProteinInfoCopyWith<ProteinInfo> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ProteinInfoCopyWith<$Res> {
  factory $ProteinInfoCopyWith(
          ProteinInfo value, $Res Function(ProteinInfo) then) =
      _$ProteinInfoCopyWithImpl<$Res, ProteinInfo>;
  @useResult
  $Res call(
      {double servingSizeGram,
      double proteinPerServing,
      double caloriesPerServing});
}

/// @nodoc
class _$ProteinInfoCopyWithImpl<$Res, $Val extends ProteinInfo>
    implements $ProteinInfoCopyWith<$Res> {
  _$ProteinInfoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? servingSizeGram = null,
    Object? proteinPerServing = null,
    Object? caloriesPerServing = null,
  }) {
    return _then(_value.copyWith(
      servingSizeGram: null == servingSizeGram
          ? _value.servingSizeGram
          : servingSizeGram // ignore: cast_nullable_to_non_nullable
              as double,
      proteinPerServing: null == proteinPerServing
          ? _value.proteinPerServing
          : proteinPerServing // ignore: cast_nullable_to_non_nullable
              as double,
      caloriesPerServing: null == caloriesPerServing
          ? _value.caloriesPerServing
          : caloriesPerServing // ignore: cast_nullable_to_non_nullable
              as double,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ProteinInfoImplCopyWith<$Res>
    implements $ProteinInfoCopyWith<$Res> {
  factory _$$ProteinInfoImplCopyWith(
          _$ProteinInfoImpl value, $Res Function(_$ProteinInfoImpl) then) =
      __$$ProteinInfoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {double servingSizeGram,
      double proteinPerServing,
      double caloriesPerServing});
}

/// @nodoc
class __$$ProteinInfoImplCopyWithImpl<$Res>
    extends _$ProteinInfoCopyWithImpl<$Res, _$ProteinInfoImpl>
    implements _$$ProteinInfoImplCopyWith<$Res> {
  __$$ProteinInfoImplCopyWithImpl(
      _$ProteinInfoImpl _value, $Res Function(_$ProteinInfoImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? servingSizeGram = null,
    Object? proteinPerServing = null,
    Object? caloriesPerServing = null,
  }) {
    return _then(_$ProteinInfoImpl(
      servingSizeGram: null == servingSizeGram
          ? _value.servingSizeGram
          : servingSizeGram // ignore: cast_nullable_to_non_nullable
              as double,
      proteinPerServing: null == proteinPerServing
          ? _value.proteinPerServing
          : proteinPerServing // ignore: cast_nullable_to_non_nullable
              as double,
      caloriesPerServing: null == caloriesPerServing
          ? _value.caloriesPerServing
          : caloriesPerServing // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$ProteinInfoImpl implements _ProteinInfo {
  const _$ProteinInfoImpl(
      {this.servingSizeGram = 30.0,
      this.proteinPerServing = 24.0,
      this.caloriesPerServing = 120.0});

  factory _$ProteinInfoImpl.fromJson(Map<String, dynamic> json) =>
      _$$ProteinInfoImplFromJson(json);

  @override
  @JsonKey()
  final double servingSizeGram;
// 1스쿱 용량 (g)
  @override
  @JsonKey()
  final double proteinPerServing;
// 1스쿱당 단백질 (g)
  @override
  @JsonKey()
  final double caloriesPerServing;

  @override
  String toString() {
    return 'ProteinInfo(servingSizeGram: $servingSizeGram, proteinPerServing: $proteinPerServing, caloriesPerServing: $caloriesPerServing)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ProteinInfoImpl &&
            (identical(other.servingSizeGram, servingSizeGram) ||
                other.servingSizeGram == servingSizeGram) &&
            (identical(other.proteinPerServing, proteinPerServing) ||
                other.proteinPerServing == proteinPerServing) &&
            (identical(other.caloriesPerServing, caloriesPerServing) ||
                other.caloriesPerServing == caloriesPerServing));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType, servingSizeGram, proteinPerServing, caloriesPerServing);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$ProteinInfoImplCopyWith<_$ProteinInfoImpl> get copyWith =>
      __$$ProteinInfoImplCopyWithImpl<_$ProteinInfoImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ProteinInfoImplToJson(
      this,
    );
  }
}

abstract class _ProteinInfo implements ProteinInfo {
  const factory _ProteinInfo(
      {final double servingSizeGram,
      final double proteinPerServing,
      final double caloriesPerServing}) = _$ProteinInfoImpl;

  factory _ProteinInfo.fromJson(Map<String, dynamic> json) =
      _$ProteinInfoImpl.fromJson;

  @override
  double get servingSizeGram;
  @override // 1스쿱 용량 (g)
  double get proteinPerServing;
  @override // 1스쿱당 단백질 (g)
  double get caloriesPerServing;
  @override
  @JsonKey(ignore: true)
  _$$ProteinInfoImplCopyWith<_$ProteinInfoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
