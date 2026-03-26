import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/errors/app_exceptions.dart';
import '../datasources/firebase_auth_datasource.dart';
import '../datasources/firestore_datasource.dart';

part 'auth_repository.g.dart';

@riverpod
AuthRepository authRepository(Ref ref) {
  return AuthRepository(
    ref.watch(firebaseAuthDataSourceProvider),
    ref.watch(firestoreDataSourceProvider),
  );
}

// 현재 Firebase User 스트림
@riverpod
Stream<User?> authStateChanges(Ref ref) {
  return ref.watch(firebaseAuthDataSourceProvider).authStateChanges;
}

class AuthRepository {
  final FirebaseAuthDataSource _authDs;
  final FirestoreDataSource _firestoreDs;

  AuthRepository(this._authDs, this._firestoreDs);

  User? get currentUser => _authDs.currentUser;

  Future<void> signInWithEmail(String email, String password) async {
    try {
      await _authDs.signInWithEmail(email, password);
    } on FirebaseAuthException catch (e) {
      throw AuthException.fromFirebase(e.code);
    }
  }

  Future<void> registerWithEmail(String email, String password, String displayName) async {
    try {
      final cred = await _authDs.createUserWithEmail(email, password);
      final uid = cred.user!.uid;
      await cred.user!.updateDisplayName(displayName);
      // 이메일 인증 메일 발송
      await cred.user!.sendEmailVerification();
      // Firestore 유저 문서 생성
      final now = DateTime.now();
      await _firestoreDs.createUser(uid, {
        'id': uid,
        'email': email,
        'displayName': displayName,
        'authProvider': 'email',
        'createdAt': now.toIso8601String(),
        'updatedAt': now.toIso8601String(),
        'isOnboarded': false,
      });
    } on FirebaseAuthException catch (e) {
      throw AuthException.fromFirebase(e.code);
    }
  }

  Future<void> sendEmailVerification() async {
    await _authDs.currentUser?.sendEmailVerification();
  }

  bool get isEmailVerified => _authDs.currentUser?.emailVerified ?? false;

  Future<void> reloadUser() async {
    await _authDs.currentUser?.reload();
  }

  Future<UserCredential> signInWithGoogle() async {
    try {
      return await _authDs.signInWithGoogle();
    } on FirebaseAuthException catch (e) {
      throw AuthException.fromFirebase(e.code);
    }
  }

  Future<void> signOut() async {
    await _authDs.signOut();
  }
}
