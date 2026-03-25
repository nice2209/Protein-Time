import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../application/home/home_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/services/notification_service_provider.dart';
import '../../data/datasources/firestore_datasource.dart';
import '../../data/repositories/auth_repository.dart';

class NotificationSettingsScreen extends ConsumerStatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  ConsumerState<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends ConsumerState<NotificationSettingsScreen> {
  bool _notificationEnabled = true;
  bool _lowStockAlert = true;
  bool _loaded = false;
  int _dailyCount = 3;

  void _loadData(Map<String, dynamic>? userData) {
    if (_loaded || userData == null) return;
    _loaded = true;
    final settings = userData['settings'];
    final profile = userData['profile'];
    setState(() {
      _notificationEnabled =
          settings?['notificationEnabled'] as bool? ?? true;
      _lowStockAlert =
          settings?['lowStockAlertEnabled'] as bool? ?? true;
      _dailyCount =
          (profile?['dailyIntakeCount'] as int?) ?? 3;
    });
  }

  Future<void> _save() async {
    final uid = ref.read(authRepositoryProvider).currentUser?.uid;
    if (uid == null) return;

    // Firestore 저장
    await ref.read(firestoreDataSourceProvider).updateUser(uid, {
      'settings.notificationEnabled': _notificationEnabled,
      'settings.lowStockAlertEnabled': _lowStockAlert,
      'updatedAt': DateTime.now().toIso8601String(),
    });

    // 실제 알림 예약/취소
    if (!kIsWeb) {
      final notifService = ref.read(notificationServiceProvider);
      if (_notificationEnabled) {
        final granted = await notifService.requestPermission();
        if (granted) {
          await notifService.scheduleIntakeNotifications(_dailyCount);
        }
      } else {
        await notifService.cancelIntakeNotifications();
      }
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('저장되었습니다'),
        backgroundColor: AppColors.success,
      ),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(userStreamProvider);
    userAsync.whenData(_loadData);

    final timeLabels = ref
        .read(notificationServiceProvider)
        .getScheduledTimeLabels(_dailyCount);

    return Scaffold(
      appBar: AppBar(
        title: const Text('알림 설정'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => context.pop(),
        ),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text('저장',
                style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.screenPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── 알림 토글 ───────────────────────────────────
            const Text('알림',
                style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('섭취 알림',
                        style:
                            TextStyle(color: AppColors.textPrimary)),
                    subtitle: const Text('설정한 시간에 프로틴 섭취 알림을 받습니다',
                        style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12)),
                    value: _notificationEnabled,
                    onChanged: (v) =>
                        setState(() => _notificationEnabled = v),
                    activeColor: AppColors.primary,
                  ),
                  const Divider(
                      height: 1,
                      indent: 16,
                      endIndent: 16,
                      color: AppColors.surfaceVariant),
                  SwitchListTile(
                    title: const Text('잔여량 부족 알림',
                        style:
                            TextStyle(color: AppColors.textPrimary)),
                    subtitle: const Text('프로틴 잔여량이 부족할 때 알림을 받습니다',
                        style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12)),
                    value: _lowStockAlert,
                    onChanged: (v) =>
                        setState(() => _lowStockAlert = v),
                    activeColor: AppColors.primary,
                  ),
                ],
              ),
            ),

            // ── 알림 시간 목록 ───────────────────────────────
            if (_notificationEnabled) ...[
              const SizedBox(height: 24),
              // ── 테스트 알림 버튼 (개발용 - 필요 시 주석 해제) ──
              // SizedBox(
              //   width: double.infinity,
              //   height: 48,
              //   child: OutlinedButton.icon(
              //     onPressed: () async {
              //       final notifService = ref.read(notificationServiceProvider);
              //       final granted = await notifService.requestPermission();
              //       if (!granted) {
              //         if (!context.mounted) return;
              //         ScaffoldMessenger.of(context).showSnackBar(
              //           const SnackBar(content: Text('알림 권한이 필요합니다')));
              //         return;
              //       }
              //       await notifService.sendTestNotification();
              //       if (!context.mounted) return;
              //       ScaffoldMessenger.of(context).showSnackBar(
              //         const SnackBar(content: Text('5초 후 테스트 알림이 옵니다')));
              //     },
              //     icon: const Icon(Icons.notifications_active_outlined,
              //         color: AppColors.primary, size: 18),
              //     label: const Text('테스트 알림 받기 (5초 후)',
              //         style: TextStyle(color: AppColors.primary)),
              //   ),
              // ),
              const SizedBox(height: 24),
              Row(
                children: [
                  const Text('예약된 알림 시간',
                      style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(width: 6),
                  Text('(하루 $_dailyCount회)',
                      style: const TextStyle(
                          color: AppColors.textHint,
                          fontSize: 12)),
                ],
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      ...timeLabels.asMap().entries.map((entry) {
                        final index = entry.key;
                        final label = entry.value;
                        return Padding(
                          padding:
                              const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: AppColors.primary
                                      .withOpacity(0.15),
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(
                                    '${index + 1}',
                                    style: const TextStyle(
                                        color: AppColors.primary,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                label,
                                style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500),
                              ),
                              const Spacer(),
                              const Icon(Icons.notifications_outlined,
                                  color: AppColors.primary, size: 18),
                            ],
                          ),
                        );
                      }),
                      if (kIsWeb) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.info_outline,
                                  color: AppColors.textSecondary,
                                  size: 14),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '로컬 알림은 모바일 앱에서만 동작합니다',
                                  style: TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 11),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                '알림 시간은 온보딩 설정의 하루 섭취 횟수 기준으로\n오전 7시부터 오후 10시 사이에 균등 배분됩니다.',
                style: TextStyle(
                    color: AppColors.textHint,
                    fontSize: 12,
                    height: 1.6),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
