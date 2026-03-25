import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/datasources/firestore_datasource.dart';
import '../../data/repositories/auth_repository.dart';

part 'intake_controller.g.dart';

@riverpod
class IntakeController extends _$IntakeController {
  @override
  AsyncValue<void> build() => const AsyncValue.data(null);

  /// 수동 섭취 기록 추가
  Future<void> addManualRecord({
    required double intakeGram,
    required double proteinGram,
    required double calories,
    DateTime? intakeAt,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final uid = ref.read(authRepositoryProvider).currentUser?.uid;
      if (uid == null) throw Exception('로그인이 필요합니다');

      final now = intakeAt ?? DateTime.now();
      await ref.read(firestoreDataSourceProvider).addIntakeRecord(uid, {
        'userId': uid,
        'amount': proteinGram,   // 규칙 필수 필드 (proteinGram 값으로 매핑)
        'intakeGram': intakeGram,
        'proteinGram': proteinGram,
        'calories': calories,
        'intakeAt': Timestamp.fromDate(now),
        'source': 'manual',
        'createdAt': Timestamp.fromDate(DateTime.now()),
      });
    });
  }

  /// 섭취 기록 삭제
  Future<void> deleteRecord(String recordId) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final uid = ref.read(authRepositoryProvider).currentUser?.uid;
      if (uid == null) throw Exception('로그인이 필요합니다');
      await ref
          .read(firestoreDataSourceProvider)
          .intakeRecords(uid)
          .doc(recordId)
          .delete();
    });
  }
}
