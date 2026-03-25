import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/services/notification_service_provider.dart';
import '../../data/datasources/firestore_datasource.dart';
import '../../data/repositories/auth_repository.dart';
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

      await ref.read(firestoreDataSourceProvider).updateUser(uid, {
        'profile': {
          'height': profile.height,
          'weight': profile.weight,
          'muscleMass': profile.muscleMass,
          'age': profile.age,
          'purpose': profile.purpose,
          'dailyIntakeCount': profile.dailyIntakeCount,
        },
        'isOnboarded': true,
        'updatedAt': DateTime.now().toIso8601String(),
      });

      // 온보딩 완료 시 알림 자동 예약 (모바일만)
      if (!kIsWeb) {
        final notifService = ref.read(notificationServiceProvider);
        final granted = await notifService.requestPermission();
        if (granted) {
          await notifService.scheduleIntakeNotifications(dailyIntakeCount);
        }
      }
    });
  }
}
