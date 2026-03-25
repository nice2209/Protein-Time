import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../data/datasources/firestore_datasource.dart';
import '../../data/repositories/auth_repository.dart';
import '../../domain/models/intake_record.dart';
import '../../domain/models/user_model.dart';

part 'home_controller.g.dart';

// 오늘 날짜 시작/끝
DateTime _todayStart() {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}

DateTime _tomorrowStart() {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day + 1);
}

// 유저 문서 스트림
@riverpod
Stream<Map<String, dynamic>?> userStream(UserStreamRef ref) {
  final uid = ref.watch(authRepositoryProvider).currentUser?.uid;
  if (uid == null) return const Stream.empty();
  return ref.watch(firestoreDataSourceProvider).watchUser(uid);
}

// 오늘 섭취 기록 스트림
@riverpod
Stream<List<IntakeRecord>> todayIntakeRecords(TodayIntakeRecordsRef ref) {
  final uid = ref.watch(authRepositoryProvider).currentUser?.uid;
  if (uid == null) return const Stream.empty();

  return ref
      .watch(firestoreDataSourceProvider)
      .watchIntakeRecords(uid, _todayStart(), _tomorrowStart())
      .map((list) => list.map((data) {
            // Firestore Timestamp → DateTime 변환
            final raw = Map<String, dynamic>.from(data);
            if (raw['intakeAt'] is Timestamp) {
              raw['intakeAt'] =
                  (raw['intakeAt'] as Timestamp).toDate().toIso8601String();
            }
            if (raw['createdAt'] is Timestamp) {
              raw['createdAt'] =
                  (raw['createdAt'] as Timestamp).toDate().toIso8601String();
            }
            return IntakeRecord.fromJson(raw);
          }).toList());
}

// 오늘 총 섭취량
@riverpod
double todayTotalGram(TodayTotalGramRef ref) {
  final records = ref.watch(todayIntakeRecordsProvider);
  return records.maybeWhen(
    data: (list) => list.fold(0.0, (sum, r) => sum + r.proteinGram),
    orElse: () => 0.0,
  );
}

// 목표 단백질량
@riverpod
double targetProteinGram(TargetProteinGramRef ref) {
  final userAsync = ref.watch(userStreamProvider);
  return userAsync.maybeWhen(
    data: (data) {
      final settings = data?['settings'];
      if (settings == null) return 90.0;
      return (settings['targetProteinGram'] as num?)?.toDouble() ?? 90.0;
    },
    orElse: () => 90.0,
  );
}

// 사용자 프로필
@riverpod
UserProfile? userProfile(UserProfileRef ref) {
  final userAsync = ref.watch(userStreamProvider);
  return userAsync.maybeWhen(
    data: (data) {
      final profile = data?['profile'];
      if (profile == null) return null;
      return UserProfile.fromJson(Map<String, dynamic>.from(profile));
    },
    orElse: () => null,
  );
}
