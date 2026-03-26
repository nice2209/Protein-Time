import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/datasources/firestore_datasource.dart';
import '../../data/repositories/auth_repository.dart';
import '../../domain/models/protein_info.dart';

part 'intake_controller.g.dart';

@riverpod
class IntakeController extends _$IntakeController {
  @override
  AsyncValue<void> build() => const AsyncValue.data(null);

  /// proteinInfo를 Firestore에서 읽어 반환. 없으면 null.
  Future<ProteinInfo?> _fetchProteinInfo(String uid) async {
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .get();
    final data = doc.data();
    final raw = data?['settings']?['proteinInfo'];
    if (raw == null || raw is! Map) return null;
    return ProteinInfo(
      servingSizeGram: (raw['servingSizeGram'] as num?)?.toDouble() ?? 30.0,
      proteinPerServing:
          (raw['proteinPerServing'] as num?)?.toDouble() ?? 24.0,
      caloriesPerServing:
          (raw['caloriesPerServing'] as num?)?.toDouble() ?? 120.0,
    );
  }

  /// 수동 섭취 기록 추가 (스쿱 수 기반)
  /// proteinInfo가 있으면 해당 값 기준, 없으면 fallback 사용
  Future<void> addManualRecord({
    required int scoops,
    DateTime? intakeAt,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final uid = ref.read(authRepositoryProvider).currentUser?.uid;
      if (uid == null) throw Exception('로그인이 필요합니다');

      final proteinInfo = await _fetchProteinInfo(uid);
      final double proteinGram;
      final double calories;
      final double intakeGram;

      if (proteinInfo != null) {
        proteinGram = scoops * proteinInfo.proteinPerServing;
        calories = scoops * proteinInfo.caloriesPerServing;
        intakeGram = scoops * proteinInfo.servingSizeGram;
      } else {
        // fallback
        proteinGram = scoops * 25.0;
        calories = scoops * 120.0;
        intakeGram = scoops * 30.0;
      }

      final now = intakeAt ?? DateTime.now();
      await ref.read(firestoreDataSourceProvider).addIntakeRecord(uid, {
        'userId': uid,
        'amount': proteinGram,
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
