import 'package:freezed_annotation/freezed_annotation.dart';

part 'intake_record.freezed.dart';
part 'intake_record.g.dart';

@freezed
class IntakeRecord with _$IntakeRecord {
  const factory IntakeRecord({
    required String id,
    required double intakeGram,
    required double proteinGram,
    required double calories,
    required DateTime intakeAt,
    @Default('manual') String source, // 'device' | 'manual'
    required DateTime createdAt,
  }) = _IntakeRecord;

  factory IntakeRecord.fromJson(Map<String, dynamic> json) =>
      _$IntakeRecordFromJson(json);
}
