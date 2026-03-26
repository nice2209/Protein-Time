import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/models/intake_schedule.dart';
import 'home_controller.dart';

part 'countdown_provider.g.dart';

/// IntakeSchedule 배열을 받아 오늘의 예정 섭취 DateTime 목록 반환
/// schedules가 비어있으면 빈 목록 반환 (fallback 하드코딩 없음)
List<DateTime> scheduledIntakeTimes({
  required List<IntakeSchedule> schedules,
}) {
  if (schedules.isEmpty) return [];
  final now = DateTime.now();
  return schedules
      .where((s) => s.enabled)
      .map((s) => DateTime(now.year, now.month, now.day, s.hour, s.minute))
      .toList()
    ..sort((a, b) => a.compareTo(b));
}

/// intakeSchedules 파싱 헬퍼 (Firestore raw data에서 변환)
List<IntakeSchedule> _parseIntakeSchedules(dynamic rawSchedules) {
  if (rawSchedules == null) return [];
  if (rawSchedules is! List) return [];
  return rawSchedules
      .whereType<Map>()
      .map((item) {
        final map = Map<String, dynamic>.from(item);
        return IntakeSchedule(
          id: map['id'] as String? ?? '',
          hour: (map['hour'] as num?)?.toInt() ?? 0,
          minute: (map['minute'] as num?)?.toInt() ?? 0,
          enabled: map['enabled'] as bool? ?? true,
          label: map['label'] as String?,
        );
      })
      .where((s) => s.id.isNotEmpty)
      .toList();
}

/// 다음 섭취 예정 시간 (null = 오늘 모두 완료 또는 스케줄 미설정)
@riverpod
DateTime? nextIntakeTime(NextIntakeTimeRef ref) {
  final recordsAsync = ref.watch(todayIntakeRecordsProvider);
  final userAsync = ref.watch(userStreamProvider);

  // intakeSchedules를 userStream에서 읽음
  final rawSchedules = userAsync.maybeWhen(
    data: (data) => data?['settings']?['intakeSchedules'],
    orElse: () => null,
  );
  final schedules = _parseIntakeSchedules(rawSchedules);

  // intakeSchedules가 없거나 비어있으면 null 반환 (화면에서 안내 문구 표시)
  if (schedules.isEmpty) return null;

  final doneCount = recordsAsync.maybeWhen(
    data: (list) => list.length,
    orElse: () => 0,
  );

  final scheduled = scheduledIntakeTimes(schedules: schedules);
  if (scheduled.isEmpty) return null;
  if (doneCount >= scheduled.length) return null; // 오늘 목표 달성

  // 완료된 횟수 이후의 첫 번째 미래 시간
  final remaining = scheduled.skip(doneCount).toList();
  if (remaining.isEmpty) return null;

  return remaining.first;
}

/// 다음 섭취까지 남은 Duration 스트림 (1초마다 갱신)
@riverpod
Stream<Duration?> countdownStream(CountdownStreamRef ref) async* {
  while (true) {
    final userAsync = ref.read(userStreamProvider);
    // intakeSchedules 설정 여부 확인
    final rawSchedules = userAsync.maybeWhen(
      data: (data) => data?['settings']?['intakeSchedules'],
      orElse: () => null,
    );
    final schedules = _parseIntakeSchedules(rawSchedules);
    if (schedules.isEmpty) {
      // 스케줄 미설정 — null 방출하여 화면에서 안내 문구 표시
      yield null;
    } else {
      final next = ref.read(nextIntakeTimeProvider);
      if (next == null) {
        yield Duration.zero;
      } else {
        final remaining = next.difference(DateTime.now());
        yield remaining.isNegative ? Duration.zero : remaining;
      }
    }
    await Future.delayed(const Duration(seconds: 1));
  }
}
