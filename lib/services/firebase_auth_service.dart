import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/account_profile.dart';

class FirebaseAuthService {
  FirebaseAuthService({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Stream<AccountProfile?> watchProfile(String uid) {
    return _firestore.collection('users').doc(uid).snapshots().map((snapshot) {
      final data = snapshot.data();
      if (!snapshot.exists || data == null) return null;
      return AccountProfile.fromMap(uid, data);
    });
  }

  Future<AccountProfile> profileFor(String uid) async {
    final snapshot = await _firestore.collection('users').doc(uid).get();
    final data = snapshot.data();
    if (!snapshot.exists || data == null) {
      throw FirebaseAuthException(
        code: 'profile-not-found',
        message: 'Profil akun tidak ditemukan. Silakan hubungi pengelola.',
      );
    }
    return AccountProfile.fromMap(uid, data);
  }

  Future<AccountProfile> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;
    if (user == null) {
      throw FirebaseAuthException(code: 'user-not-found');
    }
    final profile = await profileFor(user.uid);
    if (profile.status == AccountStatus.inactive) {
      await _auth.signOut();
      throw FirebaseAuthException(
        code: 'account-disabled',
        message: 'Akun dinonaktifkan. Hubungi administrator PadiCare.',
      );
    }
    return profile;
  }

  Future<AccountProfile> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required AccountRole role,
    required String region,
    String? institution,
    String? landArea,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;
    if (user == null) {
      throw FirebaseAuthException(code: 'user-not-found');
    }
    await user.updateDisplayName(name.trim());
    final status = role == AccountRole.petani
        ? AccountStatus.active
        : AccountStatus.pending;
    final profile = AccountProfile(
      uid: user.uid,
      name: name.trim(),
      email: email.trim().toLowerCase(),
      phone: phone.trim(),
      role: role,
      status: status,
      region: region.trim(),
      institution: institution?.trim(),
      landArea: landArea?.trim(),
    );
    await _firestore.collection('users').doc(user.uid).set({
      'uid': user.uid,
      'name': profile.name,
      'email': profile.email,
      'phone': profile.phone,
      'role': role.name,
      'accountStatus': status.name,
      'region': profile.region,
      'institution': profile.institution,
      'landArea': profile.landArea,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return profile;
  }

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  Future<void> signOut() => _auth.signOut();
}
