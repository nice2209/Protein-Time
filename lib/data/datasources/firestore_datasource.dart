import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'firestore_datasource.g.dart';

@riverpod
FirestoreDataSource firestoreDataSource(Ref ref) {
  return FirestoreDataSource(FirebaseFirestore.instance);
}

class FirestoreDataSource {
  final FirebaseFirestore _db;
  FirestoreDataSource(this._db);

  // users 컬렉션 참조
  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection('users');

  DocumentReference<Map<String, dynamic>> userDoc(String userId) =>
      _users.doc(userId);

  CollectionReference<Map<String, dynamic>> intakeRecords(String userId) =>
      _users.doc(userId).collection('intake_records');

  // 사용자 문서 생성
  Future<void> createUser(String userId, Map<String, dynamic> data) async {
    await _users.doc(userId).set(data);
  }

  // 사용자 문서 실시간 스트림
  Stream<Map<String, dynamic>?> watchUser(String userId) {
    return _users.doc(userId).snapshots().map((snap) => snap.data());
  }

  // 사용자 문서 업데이트
  Future<void> updateUser(String userId, Map<String, dynamic> data) async {
    await _users.doc(userId).update(data);
  }

  // 섭취 기록 추가
  Future<String> addIntakeRecord(
      String userId, Map<String, dynamic> data) async {
    final ref = await intakeRecords(userId).add(data);
    return ref.id;
  }

  // 날짜 범위 섭취 기록 쿼리
  Stream<List<Map<String, dynamic>>> watchIntakeRecords(
      String userId, DateTime from, DateTime to) {
    return intakeRecords(userId)
        .where('intakeAt',
            isGreaterThanOrEqualTo: Timestamp.fromDate(from),
            isLessThan: Timestamp.fromDate(to))
        .orderBy('intakeAt', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => {'id': d.id, ...d.data()}).toList());
  }
}
