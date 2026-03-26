import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/datasources/firestore_datasource.dart';

part 'bug_report_controller.g.dart';

@riverpod
class BugReportController extends _$BugReportController {
  @override
  AsyncValue<void> build() => const AsyncValue.data(null);

  Future<void> submitReport({
    required String category,
    required String title,
    required String description,
    String? currentScreen,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception('로그인이 필요합니다');

      final packageInfo = await PackageInfo.fromPlatform();
      final appVersion =
          '${packageInfo.version}+${packageInfo.buildNumber}';

      final platform = Platform.operatingSystem;

      final firestoreDs = ref.read(firestoreDataSourceProvider);
      await firestoreDs.saveBugReport({
        'uid': user.uid,
        'email': user.email ?? '',
        'displayName': user.displayName ?? '',
        'category': category,
        'title': title,
        'description': description,
        'platform': platform,
        'appVersion': appVersion,
        'currentScreen': currentScreen,
        'createdAt': Timestamp.now(),
        'status': 'pending',
      });
    });
  }
}
