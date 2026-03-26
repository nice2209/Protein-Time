import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/services/notification_service_provider.dart';
import '../../data/repositories/auth_repository.dart';
import '../../domain/models/intake_schedule.dart';
import '../../domain/models/protein_info.dart';
import '../../domain/models/user_model.dart';

part 'profile_controller.g.dart';

@riverpod
class ProfileController extends _$ProfileController {
  @override
  AsyncValue<void> build() => const AsyncValue.data(null);

  Future<void> saveOnboarding({
    required double height,
    required double weight,
    double? muscleMass,
    required int age,
    required String purpose,
    required int dailyIntakeCount,
    required ProteinInfo proteinInfo,
    required double dispenseAmountGram,
    required List<IntakeSchedule> intakeSchedules,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final uid = ref.read(authRepositoryProvider).currentUser?.uid;
      if (uid == null) throw Exception('로그인이 필요합니다');

      final profile = UserProfile(
        height: height,
        weight: weight,
        muscleMass: muscleMass,
        age: age,
        purpose: purpose,
        dailyIntakeCount: dailyIntakeCount,
      );

      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .set({
        'profile': {
          'height': profile.height,
          'weight': profile.weight,
          'muscleMass': profile.muscleMass,
          'age': profile.age,
          'purpose': profile.purpose,
          'dailyIntakeCount': profile.dailyIntakeCount,
        },
        'settings': {
          'targetProteinGram':
              proteinInfo.proteinPerServing * dailyIntakeCount,
          'dispenseAmountGram': dispenseAmountGram,
          'proteinInfo': proteinInfo.toJson(),
          'intakeSchedules':
              intakeSchedules.map((s) => s.toJson()).toList(),
          'notificationEnabled': true,
          'lowStockAlertEnabled': true,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        'isOnboarded': true,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      // 온보딩 완료 시 intakeSchedules 기반 알림 예약 (모바일만)
      if (!kIsWeb) {
        final notifService = ref.read(notificationServiceProvider);
        final granted = await notifService.requestPermission();
        if (granted) {
          await notifService.scheduleIntakeNotifications(intakeSchedules);
        }
      }
    });
  }

  Future<void> updateProfile({
    required String displayName,
    required double height,
    required double weight,
    required int age,
    required String purpose,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final uid = ref.read(authRepositoryProvider).currentUser?.uid;
      if (uid == null) throw Exception('로그인이 필요합니다');

      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .update({
        'displayName': displayName,
        'profile.height': height,
        'profile.weight': weight,
        'profile.age': age,
        'profile.purpose': purpose,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }
}
