import 'package:freezed_annotation/freezed_annotation.dart';

part 'protein_info.freezed.dart';
part 'protein_info.g.dart';

@freezed
class ProteinInfo with _$ProteinInfo {
  const factory ProteinInfo({
    @Default(30.0) double servingSizeGram,    // 1스쿱 용량 (g)
    @Default(24.0) double proteinPerServing,  // 1스쿱당 단백질 (g)
    @Default(120.0) double caloriesPerServing, // 1스쿱당 칼로리 (kcal)
  }) = _ProteinInfo;

  factory ProteinInfo.fromJson(Map<String, dynamic> json) =>
      _$ProteinInfoFromJson(json);
}
