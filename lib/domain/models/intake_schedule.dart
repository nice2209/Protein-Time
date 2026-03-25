import 'package:freezed_annotation/freezed_annotation.dart';

part 'intake_schedule.freezed.dart';
part 'intake_schedule.g.dart';

@freezed
class IntakeSchedule with _$IntakeSchedule {
  const factory IntakeSchedule({
    required String id,
    required int hour,
    required int minute,
    @Default(true) bool enabled,
    String? label,
  }) = _IntakeSchedule;

  factory IntakeSchedule.fromJson(Map<String, dynamic> json) =>
      _$IntakeScheduleFromJson(json);
}
