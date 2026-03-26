import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../application/intake/intake_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/utils/snack_bar_helper.dart';
import '../../data/datasources/firestore_datasource.dart';
import '../../data/repositories/auth_repository.dart';
import '../../domain/models/intake_record.dart';

part 'intake_records_screen.g.dart';

// 선택된 날짜 provider
@riverpod
class SelectedDate extends _$SelectedDate {
  @override
  DateTime build() => DateTime.now();

  void setDate(DateTime date) =>
      state = DateTime(date.year, date.month, date.day);
}

// 선택된 날짜의 섭취 기록
@riverpod
Stream<List<IntakeRecord>> selectedDateRecords(
    SelectedDateRecordsRef ref) {
  final uid = ref.watch(authRepositoryProvider).currentUser?.uid;
  if (uid == null) return const Stream.empty();

  final date = ref.watch(selectedDateProvider);
  final from = DateTime(date.year, date.month, date.day);
  final to = DateTime(date.year, date.month, date.day + 1);

  return ref
      .watch(firestoreDataSourceProvider)
      .watchIntakeRecords(uid, from, to)
      .map((list) => list.map((data) {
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

class IntakeRecordsScreen extends ConsumerWidget {
  const IntakeRecordsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedDate = ref.watch(selectedDateProvider);
    final recordsAsync = ref.watch(selectedDateRecordsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('섭취 기록'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => context.pop(),
        ),
      ),
      body: Column(
        children: [
          _DateSelector(
            selectedDate: selectedDate,
            onDateChanged: (d) =>
                ref.read(selectedDateProvider.notifier).setDate(d),
          ),
          recordsAsync.maybeWhen(
            data: (records) => _DaySummary(records: records),
            orElse: () => const SizedBox.shrink(),
          ),
          Expanded(
            child: recordsAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(
                    color: AppColors.primary),
              ),
              error: (e, _) => Center(
                child: Text('오류: $e',
                    style: const TextStyle(
                        color: AppColors.textSecondary)),
              ),
              data: (records) {
                if (records.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.inbox_outlined,
                            size: 48,
                            color: AppColors.textHint),
                        SizedBox(height: 12),
                        Text('이 날의 섭취 기록이 없습니다',
                            style: TextStyle(
                                color: AppColors.textSecondary)),
                      ],
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(AppSizes.screenPadding),
                  itemCount: records.length,
                  itemBuilder: (_, i) => _RecordTile(
                    record: records[i],
                    onDelete: () => _confirmDelete(
                        context, ref, records[i]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(
      BuildContext context, WidgetRef ref, IntakeRecord record) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('기록 삭제',
            style: TextStyle(color: AppColors.textPrimary)),
        content: const Text('이 섭취 기록을 삭제할까요?',
            style: TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await ref
                    .read(intakeControllerProvider.notifier)
                    .deleteRecord(record.id);
                if (context.mounted) {
                  SnackBarHelper.showSuccess(context, '기록이 삭제되었습니다');
                }
              } catch (e) {
                if (context.mounted) {
                  SnackBarHelper.showError(context, '삭제에 실패했습니다');
                }
              }
            },
            child: const Text('삭제',
                style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}

class _DateSelector extends StatelessWidget {
  final DateTime selectedDate;
  final void Function(DateTime) onDateChanged;

  const _DateSelector(
      {required this.selectedDate, required this.onDateChanged});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      color: theme.colorScheme.surface,
      padding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: Icon(Icons.chevron_left,
                color: theme.colorScheme.onSurface),
            onPressed: () => onDateChanged(
                selectedDate.subtract(const Duration(days: 1))),
          ),
          GestureDetector(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: selectedDate,
                firstDate: DateTime(2020),
                lastDate: DateTime.now(),
              );
              if (picked != null) onDateChanged(picked);
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.calendar_today_outlined,
                    size: 16,
                    color: AppColors.primary),
                const SizedBox(width: 6),
                Text(
                  _formatDate(selectedDate),
                  style: TextStyle(
                    color: theme.colorScheme.onSurface,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.chevron_right,
                color: theme.colorScheme.onSurface),
            onPressed: selectedDate.isBefore(
                    DateTime.now().subtract(const Duration(days: 1)))
                ? () => onDateChanged(
                    selectedDate.add(const Duration(days: 1)))
                : null,
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final sel = DateTime(d.year, d.month, d.day);
    if (sel == today) return '오늘';
    if (sel == today.subtract(const Duration(days: 1))) return '어제';
    return '${d.year}.${d.month.toString().padLeft(2, '0')}.${d.day.toString().padLeft(2, '0')}';
  }
}

class _DaySummary extends StatelessWidget {
  final List<IntakeRecord> records;
  const _DaySummary({required this.records});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final totalProtein =
        records.fold(0.0, (s, r) => s + r.proteinGram);
    final totalCalories =
        records.fold(0.0, (s, r) => s + r.calories);

    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          bottom: BorderSide(color: theme.dividerColor),
        ),
      ),
      child: Row(
        children: [
          _SummaryChip(
              label: '단백질',
              value: '${totalProtein.toStringAsFixed(0)}g',
              color: AppColors.primary),
          const SizedBox(width: 24),
          _SummaryChip(
              label: '칼로리',
              value: '${totalCalories.toStringAsFixed(0)}kcal',
              color: theme.colorScheme.onSurface.withOpacity(0.6)),
          const SizedBox(width: 24),
          _SummaryChip(
              label: '횟수',
              value: '${records.length}회',
              color: theme.colorScheme.onSurface.withOpacity(0.6)),
        ],
      ),
    );
  }
}

class _SummaryChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _SummaryChip(
      {required this.label,
      required this.value,
      required this.color});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: TextStyle(
                color: theme.colorScheme.onSurface.withOpacity(0.45),
                fontSize: 11)),
        Text(value,
            style: TextStyle(
                color: color,
                fontSize: 16,
                fontWeight: FontWeight.w700)),
      ],
    );
  }
}

class _RecordTile extends StatelessWidget {
  final IntakeRecord record;
  final VoidCallback onDelete;

  const _RecordTile(
      {required this.record, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final timeStr =
        '${record.intakeAt.hour.toString().padLeft(2, '0')}:${record.intakeAt.minute.toString().padLeft(2, '0')}';
    final isDevice = record.source == 'device';

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.fitness_center,
              color: AppColors.primary, size: 22),
        ),
        title: Text(
          timeStr,
          style: TextStyle(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w600,
              fontSize: 15),
        ),
        subtitle: Row(
          children: [
            Icon(
              isDevice ? Icons.bluetooth : Icons.edit_outlined,
              size: 12,
              color: theme.colorScheme.onSurface.withOpacity(0.4),
            ),
            const SizedBox(width: 4),
            Text(
              isDevice ? '디바이스 자동' : '수동 기록',
              style: TextStyle(
                  color: theme.colorScheme.onSurface.withOpacity(0.5),
                  fontSize: 12),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${record.proteinGram.toStringAsFixed(0)}g',
                  style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700),
                ),
                Text(
                  '${record.calories.toStringAsFixed(0)}kcal',
                  style: TextStyle(
                      color: theme.colorScheme.onSurface.withOpacity(0.4),
                      fontSize: 11),
                ),
              ],
            ),
            const SizedBox(width: 4),
            IconButton(
              icon: Icon(Icons.delete_outline,
                  color: theme.colorScheme.onSurface.withOpacity(0.3),
                  size: 20),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
