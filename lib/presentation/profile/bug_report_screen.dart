import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/bug_report/bug_report_controller.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/utils/error_handler.dart';
import '../../core/utils/snack_bar_helper.dart';
import '../../domain/models/bug_report.dart';
import '../common/custom_button.dart';
import '../common/custom_text_field.dart';

class BugReportScreen extends ConsumerStatefulWidget {
  const BugReportScreen({super.key});

  @override
  ConsumerState<BugReportScreen> createState() => _BugReportScreenState();
}

class _BugReportScreenState extends ConsumerState<BugReportScreen> {
  String _selectedCategory = BugReportCategories.etc;
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final title = _titleCtrl.text.trim();
    final description = _descCtrl.text.trim();

    if (title.isEmpty) {
      SnackBarHelper.showError(context, '제목을 입력해주세요');
      return;
    }
    if (description.isEmpty) {
      SnackBarHelper.showError(context, '내용을 입력해주세요');
      return;
    }

    await ref.read(bugReportControllerProvider.notifier).submitReport(
          category: _selectedCategory,
          title: title,
          description: description,
        );

    if (!mounted) return;
    final state = ref.read(bugReportControllerProvider);
    if (state.hasError) {
      SnackBarHelper.showError(
          context, ErrorHandler.getMessage(state.error));
    } else {
      SnackBarHelper.showSuccess(context, '신고가 접수되었습니다');
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading =
        ref.watch(bugReportControllerProvider).isLoading;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('버그 신고'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.screenPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '카테고리',
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(height: AppSizes.spacingItem),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: theme.inputDecorationTheme.fillColor,
                borderRadius:
                    BorderRadius.circular(AppSizes.inputRadius),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedCategory,
                  isExpanded: true,
                  dropdownColor: theme.colorScheme.surface,
                  style: TextStyle(
                      color: theme.colorScheme.onSurface, fontSize: 16),
                  items: BugReportCategories.all.map((cat) {
                    return DropdownMenuItem<String>(
                      value: cat,
                      child: Text(cat),
                    );
                  }).toList(),
                  onChanged: (v) {
                    if (v != null) {
                      setState(() => _selectedCategory = v);
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: AppSizes.spacingSection),
            Text(
              '제목',
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(height: AppSizes.spacingItem),
            CustomTextField(
              controller: _titleCtrl,
              labelText: '버그 제목을 입력하세요',
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: AppSizes.spacingSection),
            Text(
              '내용',
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(height: AppSizes.spacingItem),
            CustomTextField(
              controller: _descCtrl,
              labelText: '버그 내용을 자세히 설명해주세요',
              maxLines: 5,
              textInputAction: TextInputAction.newline,
            ),
            const SizedBox(height: AppSizes.spacingSection),
            CustomButton(
              label: '신고 접수',
              onPressed: isLoading ? null : _submit,
              isLoading: isLoading,
            ),
          ],
        ),
      ),
    );
  }
}
