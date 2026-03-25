import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'home_controller.dart';

part 'countdown_provider.g.dart';

/// 하루 섭취 횟수 기반으로 오늘의 예정 섭취 시간 목록 계산
/// 오전 7시 ~ 오후 10시 (15시간) 균등 분배
List<DateTime> scheduledIntakeTimes(int count) {
  final now = DateTime.now();
  const startMinutes = 7 * 60; // 07:00
  const endMinutes = 22 * 60; // 22:00
  final interval = (endMinutes - startMinutes) / count;

  return List.generate(count, (i) {
    final totalMinutes = (startMinutes + i * interval).round();
    return DateTime(
      now.year,
      now.month,
      now.day,
      totalMinutes ~/ 60,
      totalMinutes % 60,
    );
  });
}

/// 다음 섭취 예정 시간 (null = 오늘 모두 완료)
@riverpod
DateTime? nextIntakeTime(NextIntakeTimeRef ref) {
  final recordsAsync = ref.watch(todayIntakeRecordsProvider);
  final profile = ref.watch(userProfileProvider);

  final count = profile?.dailyIntakeCount ?? 3;
  final doneCount = recordsAsync.maybeWhen(
    data: (list) => list.length,
    orElse: () => 0,
  );

  if (doneCount >= count) return null; // 오늘 목표 달성

  final scheduled = scheduledIntakeTimes(count);
  final now = DateTime.now();

  // 완료된 횟수 이후의 첫 번째 미래 시간
  // 아직 안 먹은 스케줄 중 가장 빠른 것
  final remaining = scheduled.skip(doneCount).toList();
  if (remaining.isEmpty) return null;

  // 이미 지난 시간이면 바로 섭취 권장 (0으로 표시)
  return remaining.first;
}

/// 다음 섭취까지 남은 Duration 스트림 (1초마다 갱신)
@riverpod
Stream<Duration> countdownStream(CountdownStreamRef ref) async* {
  while (true) {
    final next = ref.read(nextIntakeTimeProvider);
    if (next == null) {
      yield Duration.zero;
    } else {
      final remaining = next.difference(DateTime.now());
      yield remaining.isNegative ? Duration.zero : remaining;
    }
    await Future.delayed(const Duration(seconds: 1));
  }
}
