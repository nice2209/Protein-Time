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

  // 버그 신고 저장
  Future<void> saveBugReport(Map<String, dynamic> data) async {
    final docRef = _db.collection('bug_reports').doc();
    await docRef.set({...data, 'id': docRef.id});
  }

  // 사용자 문서 단건 조회 (null이면 미존재)
  Future<Map<String, dynamic>?> getUserDocument(String uid) async {
    final snap = await _users.doc(uid).get();
    return snap.data();
  }

  // 사용자 문서 생성 (Google 로그인 최초 시)
  Future<void> createUserDocument(
      String uid, Map<String, dynamic> data) async {
    await _users.doc(uid).set(data);
  }

  // 사용자 데이터 전체 삭제 (계정 탈퇴 시 호출)
  Future<void> deleteUserData(String uid) async {
    // intake_records 컬렉션의 해당 uid 문서들 조회 후 배치 삭제
    final records = await intakeRecords(uid).get();
    final batch = _db.batch();
    for (final doc in records.docs) {
      batch.delete(doc.reference);
    }
    batch.delete(_users.doc(uid));
    await batch.commit();
  }
}
