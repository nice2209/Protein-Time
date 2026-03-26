import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../application/home/home_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/services/notification_service_provider.dart';
import '../../core/utils/snack_bar_helper.dart';
import '../../data/datasources/firestore_datasource.dart';
import '../../data/repositories/auth_repository.dart';
import '../../domain/models/intake_schedule.dart';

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
  List<IntakeSchedule> _schedules = [];

  void _loadData(Map<String, dynamic>? userData) {
    if (_loaded || userData == null) return;
    _loaded = true;
    final settings = userData['settings'];
    final rawSchedules = settings?['intakeSchedules'];

    setState(() {
      _notificationEnabled =
          settings?['notificationEnabled'] as bool? ?? true;
      _lowStockAlert =
          settings?['lowStockAlertEnabled'] as bool? ?? true;
      _schedules = _parseSchedules(rawSchedules);
    });
  }

  List<IntakeSchedule> _parseSchedules(dynamic raw) {
    if (raw == null || raw is! List) return [];
    return raw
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

  String _formatTime(int hour, int minute) {
    final period = hour < 12 ? '오전' : '오후';
    final displayHour = hour == 0
        ? 12
        : hour > 12
            ? hour - 12
            : hour;
    return '$period $displayHour:${minute.toString().padLeft(2, '0')}';
  }

  Future<void> _addScheduleTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked == null) return;
    final id =
        '${picked.hour}_${picked.minute}_${DateTime.now().millisecondsSinceEpoch}';
    setState(() {
      _schedules.add(IntakeSchedule(
        id: id,
        hour: picked.hour,
        minute: picked.minute,
        enabled: true,
      ));
      _schedules.sort((a, b) {
        final aMin = a.hour * 60 + a.minute;
        final bMin = b.hour * 60 + b.minute;
        return aMin.compareTo(bMin);
      });
    });
  }

  void _removeSchedule(String id) {
    setState(() {
      _schedules.removeWhere((s) => s.id == id);
    });
  }

  Future<void> _save() async {
    final uid = ref.read(authRepositoryProvider).currentUser?.uid;
    if (uid == null) return;

    await ref.read(firestoreDataSourceProvider).updateUser(uid, {
      'settings.notificationEnabled': _notificationEnabled,
      'settings.lowStockAlertEnabled': _lowStockAlert,
      'settings.intakeSchedules':
          _schedules.map((s) => s.toJson()).toList(),
      'settings.updatedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    if (!kIsWeb) {
      final notifService = ref.read(notificationServiceProvider);
      if (_notificationEnabled) {
        final granted = await notifService.requestPermission();
        if (granted) {
          await notifService.scheduleIntakeNotifications(_schedules);
        }
      } else {
        await notifService.cancelIntakeNotifications();
      }
    }

    if (!mounted) return;
    SnackBarHelper.showSuccess(context, '저장되었습니다');
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(userStreamProvider);
    userAsync.whenData(_loadData);
    final theme = Theme.of(context);

    final timeLabels = ref
        .read(notificationServiceProvider)
        .getScheduledTimeLabels(_schedules);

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
            // 알림 토글 섹션
            Text('알림',
                style: theme.textTheme.bodySmall
                    ?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: AppSizes.spacingItem),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('섭취 알림'),
                    subtitle: Text('설정한 시간에 프로틴 섭취 알림을 받습니다',
                        style: theme.textTheme.bodySmall),
                    value: _notificationEnabled,
                    onChanged: (v) =>
                        setState(() => _notificationEnabled = v),
                    activeColor: AppColors.primary,
                  ),
                  Divider(height: 1, indent: 16, endIndent: 16),
                  SwitchListTile(
                    title: const Text('잔여량 부족 알림'),
                    subtitle: Text('프로틴 잔여량이 부족할 때 알림을 받습니다',
                        style: theme.textTheme.bodySmall),
                    value: _lowStockAlert,
                    onChanged: (v) =>
                        setState(() => _lowStockAlert = v),
                    activeColor: AppColors.primary,
                  ),
                ],
              ),
            ),

            // 앱 설정 이동 버튼
            if (!kIsWeb) ...[
              const SizedBox(height: AppSizes.spacingItem),
              Card(
                child: ListTile(
                  leading: Icon(Icons.settings_outlined,
                      color: theme.colorScheme.onSurface.withOpacity(0.5),
                      size: 22),
                  title: const Text('앱 알림 권한 설정',
                      style: TextStyle(fontSize: 14)),
                  subtitle: Text('권한이 거절된 경우 여기서 변경할 수 있습니다',
                      style: theme.textTheme.bodySmall),
                  trailing: Icon(Icons.open_in_new,
                      color: theme.colorScheme.onSurface.withOpacity(0.3),
                      size: 18),
                  onTap: () => openAppSettings(),
                ),
              ),
            ],

            // 테스트 알림 버튼
            if (!kIsWeb && _notificationEnabled) ...[
              const SizedBox(height: AppSizes.spacingItem),
              Card(
                child: ListTile(
                  leading: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.notifications_active,
                        color: AppColors.primary, size: 20),
                  ),
                  title: const Text('테스트 알림 발송',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  subtitle: Text('5초 후 알림이 도착합니다',
                      style: theme.textTheme.bodySmall),
                  trailing: Icon(Icons.chevron_right,
                      color: theme.colorScheme.onSurface.withOpacity(0.3)),
                  onTap: () async {
                    final notifService = ref.read(notificationServiceProvider);
                    final granted = await notifService.requestPermission();
                    if (!mounted) return;
                    if (granted) {
                      await notifService.sendTestNotification();
                      SnackBarHelper.showSuccess(context, '5초 후 테스트 알림이 발송됩니다!');
                    } else {
                      SnackBarHelper.showError(context, '알림 권한이 없습니다. 권한을 허용해주세요.');
                    }
                  },
                ),
              ),
            ],

            // 알림 시간 목록
            if (_notificationEnabled) ...[
              const SizedBox(height: AppSizes.spacingSection),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text('예약된 알림 시간',
                          style: theme.textTheme.bodySmall
                              ?.copyWith(fontWeight: FontWeight.w600)),
                      const SizedBox(width: 6),
                      Text('(${_schedules.length}개)',
                          style: theme.textTheme.bodySmall),
                    ],
                  ),
                  TextButton.icon(
                    onPressed: _addScheduleTime,
                    icon: const Icon(Icons.add_alarm,
                        size: 18, color: AppColors.primary),
                    label: const Text('추가하기'),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.spacingItem),
              if (_schedules.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Icon(Icons.alarm_add,
                            color:
                                theme.colorScheme.onSurface.withOpacity(0.25),
                            size: 40),
                        const SizedBox(height: 12),
                        Text(
                          '설정된 섭취 시간이 없습니다.\n오른쪽 추가하기 버튼을 눌러 시간을 추가하세요.',
                          style: theme.textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                )
              else
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSizes.paddingCard),
                    child: Column(
                      children: [
                        ..._schedules.asMap().entries.map((entry) {
                          final index = entry.key;
                          final schedule = entry.value;
                          return Padding(
                            padding:
                                const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              children: [
                                Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: schedule.enabled
                                        ? AppColors.primary
                                            .withOpacity(0.12)
                                        : theme.dividerColor
                                            .withOpacity(0.5),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text(
                                      '${index + 1}',
                                      style: TextStyle(
                                          color: schedule.enabled
                                              ? AppColors.primary
                                              : theme.colorScheme.onSurface
                                                  .withOpacity(0.3),
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSizes.spacingItem),
                                Expanded(
                                  child: Text(
                                    index < timeLabels.length
                                        ? timeLabels[index]
                                        : _formatTime(
                                            schedule.hour,
                                            schedule.minute),
                                    style: TextStyle(
                                        color: schedule.enabled
                                            ? theme.colorScheme.onSurface
                                            : theme.colorScheme.onSurface
                                                .withOpacity(0.4),
                                        fontSize: 15,
                                        fontWeight: FontWeight.w500),
                                  ),
                                ),
                                Switch(
                                  value: schedule.enabled,
                                  onChanged: (v) {
                                    setState(() {
                                      _schedules[index] =
                                          _schedules[index]
                                              .copyWith(enabled: v);
                                    });
                                  },
                                  activeColor: AppColors.primary,
                                ),
                                IconButton(
                                  icon: const Icon(
                                      Icons.delete_outline,
                                      color: AppColors.error,
                                      size: 20),
                                  onPressed: () =>
                                      _removeSchedule(schedule.id),
                                ),
                              ],
                            ),
                          );
                        }),
                        if (kIsWeb) ...[
                          const SizedBox(height: AppSizes.spacingItem),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: theme.dividerColor.withOpacity(0.5),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.info_outline,
                                    color:
                                        theme.colorScheme.onSurface
                                            .withOpacity(0.5),
                                    size: 14),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    '로컬 알림은 모바일 앱에서만 동작합니다',
                                    style: theme.textTheme.bodySmall,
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
              const SizedBox(height: AppSizes.spacingItem),
              Text(
                '각 시간 옆 토글로 개별 알림을 켜거나 끌 수 있습니다.\n저장 버튼을 눌러야 변경 사항이 적용됩니다.',
                style: theme.textTheme.bodySmall?.copyWith(height: 1.6),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
